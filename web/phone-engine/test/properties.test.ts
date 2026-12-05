import { describe, expect, it } from 'vitest';

import { createEngine, type PhoneEngine } from '../src/engine';
import type { EditInput, EditResult } from '../src/types';
import { data, examples, fullEngine, index, lazily } from './load';

const engine = fullEngine();
const countries = engine.countries();

// Every selected country takes a minute, so each run takes the 24 markets, the shared codes and every odd international
// prefix. PHONE_ENGINE_FULL=1 takes all 245 (run it when the metadata or the rules change).
const SAMPLE = new Set(
  (
    'BR PT ES MX US AR CO CL PE IT FR DE AT CH GB IE AU NZ ZA IN TR ID SA AE CA JP FI NL GG IM KZ RU PR VA ' +
    'GY MN KE CV WS KP HK KR BO IL CN CU PW TH NG TW UY SG AC'
  ).split(' '),
);
const selectedCountries =
  process.env['PHONE_ENGINE_FULL'] === '1' ? countries : countries.filter(({ country }) => SAMPLE.has(country));

/** Every digit of a text, in any of the scripts the engine reads, as ASCII. */
function digitsOf(text: string): string {
  const zeros = [0x30, 0x660, 0x6f0, 0x966, 0xff10];
  return Array.from(text)
    .map((character) => {
      const point = character.codePointAt(0) ?? 0;
      const zero = zeros.find((first) => point >= first && point < first + 10);
      return zero === undefined ? '' : String(point - zero);
    })
    .join('');
}

// A small fixed random source: the same runs every time.
function random(seed: number): (below: number) => number {
  let state = seed;
  return (below) => {
    state = (Math.imul(state, 1_664_525) + 1_013_904_223) >>> 0;
    return Math.floor((state / 4_294_967_296) * below);
  };
}

/** What the digits must be after an edit, worked out without the engine. */
function expectedDigits(input: EditInput): string {
  const { text, start, end, replacement, action } = input;
  if (action === 'replaceAll') return digitsOf(replacement);
  const head = digitsOf(text.slice(0, start));
  const removed = text.slice(start, end);
  const tail = digitsOf(text.slice(end));
  // With no selection, the key takes the nearest character that is not a separator: usually a digit.
  const separators = /^[ ()./\-\u{2066}]*$/u;
  if (action === 'backspace' && separators.test(removed)) {
    const last =
      Array.from(text.slice(0, end))
        .filter((character) => !separators.test(character))
        .pop() ?? '';
    return (digitsOf(last) === '' ? head : head.slice(0, -1)) + tail;
  }
  if (action === 'deleteForward' && separators.test(removed)) {
    const first = Array.from(text.slice(start)).find((character) => !separators.test(character)) ?? '';
    return head + (digitsOf(first) === '' ? tail : tail.slice(1));
  }
  if (action === 'cut' || action === 'backspace' || action === 'deleteForward') return head + tail;
  return head + digitsOf(replacement) + tail;
}

function checkDigits(input: EditInput, answer: EditResult): void {
  const wanted = expectedDigits(input);
  const got = digitsOf(answer.text);
  if (got === wanted) return;
  if (answer.isInternational) {
    // An international prefix became the plus it stands for: the same digits after it.
    expect(answer.text.startsWith('+')).toBe(true);
    expect(/^(00|011|010|0011|009|001|119|8~?10)/.test(wanted) && wanted.endsWith(got), JSON.stringify({ input, answer, wanted })).toBe(true);
    return;
  }
  // The only other way out: the calling code moved to the control and the same number stays in the field.
  expect(answer.country).not.toBeNull();
  const read = engine.parse(answer.text, answer.country, 'business');
  expect(read.ok, JSON.stringify({ input, answer, wanted })).toBe(true);
  if (read.ok)
    expect(wanted.endsWith(read.e164.slice(1 + read.callingCode.length)), JSON.stringify({ input, answer })).toBe(true);
}

describe('no digit is lost', () => {
  it('when every example is typed digit by digit, with and without its trunk prefix, its code and a plus', () => {
    for (const { country, digits, e164 } of examples) {
      const national = engine.format(e164)?.national ?? '';
      for (const typed of new Set([digits, digitsOf(national), e164, e164.slice(1), `00${e164.slice(1)}`])) {
        let text = '';
        for (const [position, character] of Array.from(typed).entries()) {
          text = engine.edit({
            text,
            start: text.length,
            end: text.length,
            replacement: character,
            action: 'insert',
            country,
            chosen: true,
          }).text;
          const soFar = digitsOf(typed.slice(0, position + 1));
          const shown = text.replace(/[^0-9+]/g, '');
          // 00 and a number of another country: the prefix became the plus it stands for.
          if (typed.startsWith('00') && shown.startsWith('+')) expect(`00${shown.slice(1)}`).toBe(soFar);
          else expect(shown).toBe((typed.startsWith('+') ? '+' : '') + soFar);
        }
        // And back again, one key at a time, from the end: no backspace is ever stuck.
        for (let left = digitsOf(text).length; left > 0; left -= 1) {
          const answer = engine.edit({
            text,
            start: text.length,
            end: text.length,
            replacement: '',
            action: 'backspace',
            country,
            chosen: true,
          });
          expect(digitsOf(answer.text).length).toBe(left - 1);
          text = answer.text;
        }
      }
    }
  }, 120_000);

  it('in 60,000 random edits at random places', () => {
    const next = random(20_261_203);
    const actions = ['insert', 'backspace', 'deleteForward', 'paste', 'autofill', 'cut', 'replaceAll'] as const;
    const pieces = [
      '1',
      '9',
      '0',
      '+',
      '٣',
      '५',
      '-',
      ' ',
      '(',
      ')',
      '/',
      '.',
      'a',
      ',',
      '55',
      '11 9',
      '+33612345678',
      '(11) 91234-5678',
      '00',
      'tel:+33612345678',
      '😀',
      '⁦',
      '',
    ];
    for (let run = 0; run < 300; run += 1) {
      let state = { text: '', country: countries[next(countries.length)]?.country ?? null, chosen: next(2) === 1 };
      for (let step = 0; step < 200; step += 1) {
        const action = actions[next(actions.length)] ?? 'insert';
        const replacement = pieces[next(pieces.length)] ?? '';
        const size = action === 'replaceAll' ? replacement.length : state.text.length;
        const a = next(size + 1);
        const b = next(3) === 0 ? next(size + 1) : a;
        const input: EditInput = { ...state, start: Math.min(a, b), end: Math.max(a, b), replacement, action };
        const answer = engine.edit(input);
        checkDigits(input, answer);
        expect(answer.start).toBe(answer.end);
        expect(answer.start).toBeGreaterThanOrEqual(0);
        expect(answer.start).toBeLessThanOrEqual(answer.text.length);
        // Never inside a pair of units.
        expect(
          /^[�-�]/.test(answer.text.slice(answer.start)) && /[�-�]$/.test(answer.text.slice(0, answer.start)),
        ).toBe(false);
        state = { text: answer.text.length > 80 ? '' : answer.text, country: answer.country, chosen: answer.chosen };
      }
    }
  }, 120_000);

  it('when the country changes', () => {
    for (const { digits } of examples.slice(0, 120)) {
      let text = digits;
      for (const { country } of countries) {
        text = engine.edit({
          text,
          start: 0,
          end: 0,
          replacement: text,
          action: 'replaceAll',
          country,
          chosen: true,
        }).text;
        expect(digitsOf(text)).toBe(digits);
      }
    }
  }, 120_000);
});

describe('the control shows the country of the number that will be saved', () => {
  it('for every example after every international prefix, typed, pasted or filled, in every selected country', () => {
    let moved = 0;
    for (const { e164 } of examples) {
      for (const selected of selectedCountries) {
        for (const prefix of ['00', '011', '010', '0011', '+', '']) {
          const typed = prefix + e164.slice(1);
          for (const action of ['insert', 'paste', 'replaceAll'] as const) {
            const answer = engine.edit({
              text: '',
              start: typed.length,
              end: typed.length,
              replacement: typed,
              action,
              country: selected.country,
              chosen: false,
              suggested: selected.country,
            });
            const read = engine.parse(answer.text, answer.country, 'business');
            if (!read.ok) continue;
            const where = `${action} ${typed} in ${selected.country}: ${JSON.stringify(answer)} saves ${read.e164}`;
            expect(answer.callingCode, where).toBe(read.callingCode);
            if (answer.country !== null) expect(index.codes[read.callingCode], where).toContain(answer.country);
            if (read.callingCode !== selected.callingCode) moved += 1;
          }
        }
      }
    }
    expect(moved).toBeGreaterThan(10_000);
  }, 300_000);
});

describe('an empty field has a country', () => {
  it('after any text is deleted, for every calling code typed with its plus', () => {
    for (const [code] of Object.entries(index.codes)) {
      let state = { text: '', country: 'BR' as string | null, chosen: false };
      for (const replacement of `+${code}`) {
        const end = state.text.length;
        state = engine.edit({ ...state, start: end, end, replacement, action: 'insert', suggested: 'BR' });
      }
      while (state.text !== '') {
        const end = state.text.length;
        state = engine.edit({ ...state, start: end, end, replacement: '', action: 'backspace', suggested: 'BR' });
      }
      expect(state.country, `+${code}`).not.toBeNull();
    }
  });
});

describe('a number is never read as another number', () => {
  it('for every example, in every selected country, in every way to write it: the same number or a refusal', () => {
    let checks = 0;
    let refused = 0;
    for (const { country, e164, digits } of examples) {
      const shown = engine.format(e164);
      expect(shown, e164).not.toBeNull();
      const international = shown?.international ?? '';
      const own = [digits, shown?.national ?? ''];
      for (const text of own) {
        const answer = engine.parse(text, country, 'client');
        if (answer.ok) expect(answer.e164).toBe(e164);
        else refused += 1;
      }
      const plain = engine.parse(e164, country, 'client');
      for (const selected of selectedCountries) {
        for (const text of [e164, international, `tel:${e164}`, `⁦${international.replace('+', '＋')}⁩`]) {
          checks += 1;
          const answer = engine.parse(text, selected.country, 'client');
          expect(answer.ok, text).toBe(plain.ok);
          if (answer.ok) expect(answer.e164, text).toBe(e164);
        }
        for (const prefix of ['00', '011', '010', '0011', '810', '0015', '009', '']) {
          if (prefix === '' && selected.country === country) continue;
          checks += 1;
          const typed = prefix + e164.slice(1);
          const answer = engine.parse(typed, selected.country, 'client');
          if (!answer.ok) continue;
          const where = `${typed} in ${selected.country} became ${answer.e164}`;
          const foreign = answer.callingCode !== selected.callingCode;
          const own = (data.codes[selected.callingCode]?.countries[selected.country] ?? [])[1];
          // 00, and the country's own prefix, mean plus: the number they were written for, or a refusal.
          if (prefix === '00' && (foreign || !e164.startsWith(`+${answer.callingCode}`)))
            expect(answer.e164, where).toBe(e164);
          if (foreign && prefix === own) expect(answer.e164, where).toBe(e164);
          // Any other text may be a longer number after 00 (+94 0 71... loses its trunk zero), but never with new
          // digits.
          if (foreign)
            expect(
              typed.includes(answer.callingCode) && typed.endsWith(answer.e164.slice(1 + answer.callingCode.length)),
              where,
            ).toBe(true);
        }
      }
    }
    expect(checks).toBeGreaterThan(selectedCountries.length * 5_000);
    expect(refused).toBeLessThan(examples.length * 0.04);
  }, 300_000);

  it('for the examples of siblings under a shared code: the chosen country is kept', () => {
    for (const { code, e164 } of examples) {
      const siblings = index.codes[code] ?? [];
      for (const sibling of siblings) {
        const answer = engine.parse(e164, sibling, 'business');
        if (answer.ok) expect(answer).toMatchObject({ e164, country: sibling });
      }
    }
  });

  it('for an extra zero before any Brazilian area code', () => {
    const next = random(55);
    for (let area = 11; area < 100; area += 1) {
      for (let run = 0; run < 40; run += 1) {
        const subscriber =
          run % 2 === 0
            ? `9${String(next(100_000_000)).padStart(8, '0')}`
            : `${2 + next(4)}${String(next(10_000_000)).padStart(7, '0')}`;
        const answer = engine.parse(`00${area}${subscriber}`, 'BR', 'client');
        if (answer.ok) expect(answer.callingCode).toBe('55');
      }
    }
  });
});

describe('one calling code at a time gives the same answers as all data (decision K)', () => {
  it('for a sample of texts in every country', () => {
    const next = random(7);
    const web: PhoneEngine = createEngine(index);
    for (const { country } of countries) {
      for (let run = 0; run < 12; run += 1) {
        const example = examples[next(examples.length)];
        if (example === undefined) continue;
        const texts = [
          example.e164,
          `00${example.e164.slice(1)}`,
          `011${example.e164.slice(1)}`,
          example.digits,
          example.digits.slice(0, -2),
          example.e164.slice(1),
        ];
        for (const text of texts) {
          const answer = lazily(
            web,
            () => web.parse(text, country, 'client'),
            (value) => (!value.ok && value.reason === 'needsData' ? value.callingCode : null),
          );
          expect(answer).toEqual(engine.parse(text, country, 'client'));
        }
      }
    }
  });
});

describe('a missing calling code', () => {
  it('is asked for, never answered as a wrong number', () => {
    const empty = createEngine(data.index);
    expect(empty.parse('11961234567', 'BR', 'client')).toEqual({ ok: false, reason: 'needsData', callingCode: '55' });
    expect(empty.same('+5511961234567', null, '11961234567', 'BR', 'client')).toBe('needsData');
    expect(empty.same('letters', 'BR', '11961234567', 'BR', 'client')).toBe('unreadableFirst');
  });
});

describe('speed and size', () => {
  it('answers a paste of 100,000 characters at once', () => {
    const paste = '+5511912345678 '.repeat(6_667);
    const started = performance.now();
    for (let run = 0; run < 100; run += 1) {
      expect(engine.parse(paste, 'BR', 'client')).toEqual({ ok: false, reason: 'inputTooLong' });
      expect(
        engine.edit({ text: '', start: 0, end: 0, replacement: paste, action: 'paste', country: 'BR', chosen: false })
          .text,
      ).toBe(paste);
    }
    expect(performance.now() - started).toBeLessThan(500);
  });

  it('answers one key at once in a field full of separators', () => {
    const text = '-'.repeat(100_000);
    const started = performance.now();
    expect(
      engine.edit({
        text,
        start: 100_000,
        end: 100_000,
        replacement: '',
        action: 'backspace',
        country: 'BR',
        chosen: false,
      }).text,
    ).toBe('');
    expect(
      engine.edit({
        text: `1${text}`,
        start: 100_001,
        end: 100_001,
        replacement: '',
        action: 'backspace',
        country: 'BR',
        chosen: false,
      }).text,
    ).toBe(text);
    expect(performance.now() - started).toBeLessThan(500);
  });

  it('never throws, whatever it is given', () => {
    const odd = [undefined, null, 5, {}, [], NaN, '�', ' '] as unknown as string[];
    for (const value of odd) {
      for (const country of [...odd, 'BR']) {
        expect(() => engine.parse(value, country, 'client')).not.toThrow();
        expect(() => engine.format(value)).not.toThrow();
        expect(() => engine.isCanonical(value)).not.toThrow();
        expect(() => engine.example(country, 'mobile')).not.toThrow();
        expect(() => engine.same(value, country, value, country, 'client')).not.toThrow();
        expect(() =>
          engine.edit({
            text: value,
            start: value as unknown as number,
            end: -4,
            replacement: value,
            action: 'paste',
            country,
            chosen: false,
          }),
        ).not.toThrow();
      }
    }
  });
});

describe('the catalog', () => {
  it('offers every country of the metadata once, and each one parses its own examples', () => {
    expect(countries.length).toBe(245);
    expect(new Set(countries.map((entry) => entry.country)).size).toBe(countries.length);
    for (const { country, callingCode } of countries) {
      expect(index.codes[callingCode]).toContain(country);
      for (const line of ['mobile', 'fixed'] as const) {
        const example = engine.example(country, line);
        if (example === null) continue;
        const answer = engine.parse(example, country, 'client');
        // Countries whose own example is a short line or a hand rule are refused, never changed.
        if (answer.ok) expect(answer.country).toBe(country);
      }
    }
  });

  it('formats with no hidden marks and keeps every digit of a stored number', () => {
    for (const { e164 } of examples) {
      const shown = engine.format(e164);
      expect(shown?.international.replace(/[^0-9+]/g, '')).toBe(e164);
      expect(shown?.international).toMatch(/^\+[0-9 ()./-]+$/);
      expect(shown?.national).toMatch(/^[0-9 ()./-]+$/);
    }
    expect(engine.format('')).toBeNull();
    expect(engine.format('+')).toBeNull();
    expect(engine.format('+0123456789')).toBeNull();
  });

  it('has data for every assigned code', () => {
    expect(Object.keys(data.codes).sort()).toEqual([...Object.keys(index.codes), ...index.nonGeographic].sort());
  });
});
