// The address on the page is written in the app's order (BusinessLocationFormat, VisitAddress.lines): the city and the
// postal code in each country's own order, so a client's address reads the same in her booking and on the iPhone.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { describe, expect, it } from 'vitest';

import { CITY_FIRST_REGIONS, cleanText, placeLine } from '../../src/app/booking/addressOrder';
import { EMPTY_ADDRESS, addressLines } from '../../src/app/booking/homeAddress';

const swift = readFileSync(fileURLToPath(new URL('../../../BelloHub/Models/Business/BusinessLocationFormat.swift', import.meta.url)), 'utf8');

describe('the address order', () => {
  it('uses the app\'s own list of city-first regions', () => {
    const list = /cityFirstRegions: Set<String> = \[([^\]]*)\]/.exec(swift)?.[1] ?? '';
    const regions = [...list.matchAll(/"([A-Z]{2})"/g)].map((match) => match[1]);
    expect(regions.length).toBeGreaterThan(0);
    expect([...CITY_FIRST_REGIONS].sort()).toEqual(regions.sort());
  });

  it.each([
    ['BR', 'São Paulo', '01310-100', 'São Paulo 01310-100'],
    ['US', 'Austin', '78701', 'Austin 78701'],
    ['GB', 'London', 'SW1A 1AA', 'London SW1A 1AA'],
    ['DE', 'Berlin', '10115', '10115 Berlin'],
    ['IT', 'Roma', '00184', '00184 Roma'],
    ['JP', 'Tokyo', '100-0001', '100-0001 Tokyo'],
    ['pt', 'Lisboa', '1000-001', '1000-001 Lisboa'],
  ])('%s writes "%s" and "%s" as "%s"', (country, city, postal, line) => {
    expect(placeLine(city, postal, country)).toBe(line);
  });

  it('is the city alone without a postal code, and cleans white space like the app', () => {
    expect(placeLine('Berlin', '  ', 'DE')).toBe('Berlin');
    expect(placeLine('Rio de\nJaneiro ', ' 20040-002', 'BR')).toBe('Rio de Janeiro 20040-002');
    expect(placeLine('Madrid', '28013', undefined)).toBe('28013 Madrid');
    expect(cleanText('  a \t b  ')).toBe('a b');
  });

  it('gives the whole address the same order as the app\'s visit address', () => {
    const address = { ...EMPTY_ADDRESS, street: '221B Baker Street', extra: 'Flat 2', city: 'London', postal: 'NW1 6XE' };
    expect(addressLines(address, 'GB')).toEqual(['221B Baker Street, Flat 2', 'London NW1 6XE']);
    expect(addressLines({ ...address, street: 'Via del Corso 12', extra: '', city: 'Roma', postal: '00186' }, 'IT')).toEqual(['Via del Corso 12', '00186 Roma']);
  });
});
