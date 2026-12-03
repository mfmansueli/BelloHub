// The mock server takes the numbers the real server takes: the shape of its committed contract and the code of a country.
// A floor changed in one of them and not in the other fails here.

import { readFileSync } from 'node:fs';

import { beforeAll, describe, expect, it } from 'vitest';

import { GEOGRAPHIC_CALLING_CODES } from '../../phone-engine/generated/callingCodes.generated';
import { MockApi } from '../mock-server/api';

interface Row {
  readonly kind: string;
  readonly value?: string;
  readonly e164?: string;
}

const read = (path: string): unknown => JSON.parse(readFileSync(new URL(path, import.meta.url), 'utf8'));
const schemas = read('../../../firebase/functions/contracts/schemas.json') as { joinWaitlist: { input: { properties: { phone: { pattern: string } } } } };
const shape = new RegExp(schemas.joinWaitlist.input.properties.phone.pattern);
const serverTakes = (phone: string): boolean => shape.test(phone) && [...GEOGRAPHIC_CALLING_CODES].some((code) => phone.startsWith(`+${code}`));
const rows = (read('../../phone-engine/fixtures/phone-fixtures.json') as { cases: Row[] }).cases;
const numbers = [...rows.flatMap((row) => row.value ?? row.e164 ?? []), '+1234567', '+12345678', '+99912345678', '+80012345678', '+0123456789'];

const api = new MockApi();

beforeAll(() => api.init());

function mockTakes(phone: unknown): boolean {
  try {
    api.joinWaitlist({ slug: 'maria', name: 'Paula', phone, locale: 'en', dayFrom: '2026-10-03', dayTo: '2026-10-05' });
    return true;
  } catch (error) {
    expect(error).toMatchObject({ code: 'INVALID_ARGUMENT', details: { fields: ['phone'] } });
    return false;
  }
}

describe('a phone sent to the mock server', () => {
  it('is taken or refused as the real server does', () => {
    expect(numbers.filter(serverTakes).length).toBeGreaterThan(200);
    for (const phone of numbers) expect(mockTakes(phone), phone.slice(0, 40)).toBe(serverTakes(phone));
    for (const phone of [5511987654321, null, undefined]) expect(mockTakes(phone), String(phone)).toBe(false);
  });

  it('fills a missing phone of a visit, never replaces one (D82)', () => {
    const { token } = api.seedBooking({ slug: 'maria', startsInMinutes: 1200, phone: '' });
    expect(() => api.confirmPresence({ token, client: { phone: '+99912345678' } })).toThrow('INVALID_ARGUMENT');
    expect(api.confirmPresence({ token, client: { phone: '+12025550100' } })).toMatchObject({ phone: '+12025550100' });
    expect(api.confirmPresence({ token, client: { phone: '+12025550199', email: 'other@example.com' } })).toMatchObject({ phone: '+12025550100' });
  });
});
