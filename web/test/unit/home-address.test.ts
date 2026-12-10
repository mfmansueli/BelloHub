// D236: the address of a home visit. The one owner of its rules (app/booking/homeAddress.ts): when Bk-2 asks for it,
// the fields per country, the shape checks, the gentle "outside her area" note, the sealed payload; the draft that
// keeps it through a refresh, "Remember on this device", the envelope's size, and the catalog part that holds its words.

import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import {
  EMPTY_ADDRESS,
  addressFormat,
  addressLines,
  addressPayload,
  addressProblems,
  isEmptyAddress,
  mayBeOutsideArea,
  needsAddress,
  parseAddress,
  placeKey,
  postalRequired,
  type HomeAddress,
} from '../../src/app/booking/homeAddress';
import { emptyDraft, initialState, reduce } from '../../src/app/booking/machine';
import { parseDraft, serializeDraft } from '../../src/app/booking/store';
import { PAYLOAD_LIMITS, paddingUnit } from '../../src/crypto/envelope';
import { keepAddress, rememberedAddress } from '../../src/lib/rememberedAddress';
import { STORAGE_KEYS } from '../../src/lib/storage';

const NOW = new Date('2026-12-09T12:00:00Z');

function makeAddress(overrides: Partial<HomeAddress> = {}): HomeAddress {
  return { ...EMPTY_ADDRESS, street: 'Rua das Flores 120', city: 'São Paulo', postal: '01310-100', ...overrides };
}

describe('when Bk-2 asks for the address', () => {
  it('always on a home-visits-only page, on a both page only for "At your home", never on a studio page', () => {
    expect(needsAddress({ visitMode: 'clientHomes' }, false)).toBe(true);
    expect(needsAddress({ visitMode: 'both' }, true)).toBe(true);
    expect(needsAddress({ visitMode: 'both' }, false)).toBe(false);
    expect(needsAddress({ visitMode: 'studio' }, true)).toBe(false);
    expect(needsAddress({}, true)).toBe(false);
  });
});

describe('the fields follow her business country', () => {
  it('asks a neighbourhood where addresses use one, and no postal code where the country has none', () => {
    expect(addressFormat('BR').area).toBe(true);
    expect(addressFormat('MX').area).toBe(true);
    expect(addressFormat('DE').area).toBe(false);
    expect(addressFormat('AE').postal).toBeNull();
    expect(addressFormat('br')).toEqual(addressFormat('BR'));
  });

  it('checks only the shape of the postal code, required where the country has a known one', () => {
    const problems = (country: string, postal: string) => addressProblems(makeAddress({ postal }), country).postal;
    expect(problems('BR', '01310-100')).toBeUndefined();
    expect(problems('BR', '01310100')).toBeUndefined();
    expect(problems('BR', '0131')).toBe('postalInvalid');
    expect(problems('BR', '')).toBe('required');
    expect(problems('PT', '1000-001')).toBeUndefined();
    expect(problems('GB', 'SW1A 1AA')).toBeUndefined();
    expect(problems('GB', '12345')).toBe('postalInvalid');
    expect(problems('US', '10001-1234')).toBeUndefined();
    expect(problems('IN', '110001')).toBeUndefined();
    expect(problems('AE', 'anything')).toBeUndefined();
    // A country the page has no shape for: optional, letters and digits.
    expect(postalRequired('NZ')).toBe(false);
    expect(problems('NZ', '')).toBeUndefined();
    expect(problems('NZ', '6011')).toBeUndefined();
    expect(problems('NZ', '<b>')).toBe('postalInvalid');
  });

  it('needs the street and the city; the rest is optional', () => {
    expect(addressProblems(EMPTY_ADDRESS, 'BR')).toEqual({ street: 'required', city: 'required', postal: 'required' });
    expect(addressProblems(makeAddress({ street: '   ' }), 'BR')).toEqual({ street: 'required' });
    expect(addressProblems(makeAddress(), 'BR')).toEqual({});
  });
});

describe('outside her area: a gentle note, never a block', () => {
  const pro = { city: 'São Paulo', serviceArea: 'Zona Sul e Centro' };

  it('reads cities without accents, case or punctuation', () => {
    expect(placeKey('  São-Paulo ')).toBe('sao paulo');
    expect(mayBeOutsideArea(makeAddress({ city: 'sao paulo' }), pro)).toBe(false);
    expect(mayBeOutsideArea(makeAddress({ city: 'Campinas' }), pro)).toBe(true);
  });

  it('a neighbourhood her area names is inside, and a page with no city nor area never says it', () => {
    expect(mayBeOutsideArea(makeAddress({ city: 'Santo André', area: 'Centro' }), { serviceArea: 'Zona Sul e Centro' })).toBe(false);
    expect(mayBeOutsideArea(makeAddress({ city: 'Campinas' }), {})).toBe(false);
    expect(mayBeOutsideArea(makeAddress({ city: '' }), pro)).toBe(false);
  });
});

describe('the sealed payload (kind address)', () => {
  it('carries the country, the trimmed parts and the booking, and leaves out what she did not fill', () => {
    const payload = addressPayload(makeAddress({ street: ' Rua das Flores 120 ', extra: 'apto 42', directions: '' }), 'br', 'bk-1', NOW);
    expect(payload).toEqual({
      schema: 1,
      bookingId: 'bk-1',
      address: { country: 'BR', street: 'Rua das Flores 120', extra: 'apto 42', city: 'São Paulo', postal: '01310-100' },
      submittedAt: NOW.toISOString(),
    });
  });

  it('fits the server cap for an address even with every field at its longest', () => {
    const longest = makeAddress({ street: 'ã'.repeat(500), extra: 'ã'.repeat(500), area: 'ã'.repeat(500), city: 'ã'.repeat(500), postal: '1'.repeat(50), directions: 'ã'.repeat(900) });
    const bytes = new TextEncoder().encode(JSON.stringify(addressPayload(longest, 'BR', 'b'.repeat(40), NOW))).length;
    expect(bytes).toBeLessThan(PAYLOAD_LIMITS.address);
    expect(PAYLOAD_LIMITS.address).toBe(4 * 1024);
    expect(paddingUnit('address', false)).toBe(1024);
  });

  it('reads as the professional reads it in the app, one line per part', () => {
    expect(addressLines(makeAddress({ extra: 'apto 42', area: 'Jardins' }), 'BR')).toEqual(['Rua das Flores 120, apto 42', 'Jardins', 'São Paulo 01310-100']);
    expect(addressLines(makeAddress({ street: '  Rua  das\nFlores 120 ', postal: '' }), 'BR')).toEqual(['Rua das Flores 120', 'São Paulo']);
  });
});

describe('the draft keeps it through a refresh', () => {
  it('round-trips the address and "Remember", and drops anything unexpected', () => {
    let state = initialState(emptyDraft('maria', 'BR', 'key'));
    expect(state.draft.address).toEqual(EMPTY_ADDRESS);
    expect(state.draft.rememberAddress).toBe(false);
    state = reduce(state, { type: 'setAddress', address: makeAddress(), remember: true });
    const back = parseDraft(serializeDraft(state.draft), 'maria', 'BR');
    expect(back.address).toEqual(makeAddress());
    expect(back.rememberAddress).toBe(true);
    expect(parseAddress({ street: 3, city: 'x'.repeat(200) })).toEqual({ ...EMPTY_ADDRESS, city: 'x'.repeat(80) });
    expect(parseAddress('nope')).toEqual(EMPTY_ADDRESS);
    expect(isEmptyAddress(parseAddress(null))).toBe(true);
  });

  it('a new booking starts without it', () => {
    const state = reduce(reduce(initialState(emptyDraft('maria', 'BR', 'key')), { type: 'setAddress', address: makeAddress(), remember: false }), { type: 'reset' });
    expect(state.draft.address).toEqual(EMPTY_ADDRESS);
  });
});

/** The browser's localStorage, in memory. */
function memoryStorage(): Pick<Storage, 'getItem' | 'setItem' | 'removeItem'> {
  const data = new Map<string, string>();
  return {
    getItem: (key) => data.get(key) ?? null,
    setItem: (key, value) => {
      data.set(key, value);
    },
    removeItem: (key) => {
      data.delete(key);
    },
  };
}

describe('Remember on this device (off by default)', () => {
  beforeEach(() => {
    vi.stubGlobal('window', { localStorage: memoryStorage() });
  });
  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it('keeps it only when she asked, and forgets it when she unticks', () => {
    keepAddress(makeAddress(), false);
    expect(window.localStorage.getItem(STORAGE_KEYS.homeAddress)).toBeNull();
    keepAddress(makeAddress(), true);
    expect(rememberedAddress()).toEqual(makeAddress());
    keepAddress(makeAddress(), false);
    expect(rememberedAddress()).toBeNull();
  });

  it('a damaged entry is nothing', () => {
    window.localStorage.setItem(STORAGE_KEYS.homeAddress, '{not json');
    expect(rememberedAddress()).toBeNull();
  });
});

describe('the words live in a part loaded with the screen', () => {
  const read = (path: string): Record<string, string> => JSON.parse(readFileSync(resolve(__dirname, '../../src/i18n', path), 'utf8')) as Record<string, string>;

  it('every language has the part, and none of its words weigh on the page file', () => {
    const keys = Object.keys(read('parts/home/en.json')).sort();
    for (const locale of ['pt-BR', 'pt-PT', 'es-MX', 'es-419', 'es', 'en-GB', 'it', 'fr', 'de', 'tr', 'id', 'hi', 'ar']) {
      expect(Object.keys(read(`parts/home/${locale}.json`)).sort(), locale).toEqual(keys);
      expect(Object.keys(read(`${locale}.json`)).filter((key) => key.startsWith('addr.')), locale).toEqual([]);
    }
  });
});
