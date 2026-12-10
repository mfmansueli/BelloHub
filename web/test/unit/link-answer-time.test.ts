// P9 (W8b, D254): an answered link says when the answer arrived, a time only, in the reader's own time zone.

import { describe, expect, it } from 'vitest';

import { formLinkView, parseWireFormLink } from '../../src/api/parse';
import { Formatter } from '../../src/lib/format';
import { receivedWhen } from '../../src/routes/form/visitTime';

const base = {
  linkId: 'e1e2e3e4-0000-4000-8000-000000000001', slug: 'maria', expiresAt: '2027-01-05T10:00:00.000Z', answered: true,
  professional: { displayName: 'Maria Souza', locales: ['en'] },
  inboxKey: { keyId: 'abcdefghijk', alg: 'hpke-v1', pub: 'A'.repeat(43) },
  content: { kind: 'health', formVersion: 2, template: { questions: [] } },
};
const profile = { slug: 'maria', displayName: 'Maria Souza', locales: ['en'] } as never;

describe('the time of the answer (W8b)', () => {
  it('is carried when the server sends it, and absent from an older server', () => {
    expect(formLinkView(parseWireFormLink({ ...base, answeredAt: '2026-12-08T09:30:00.000Z' }), profile).answeredAt).toBe('2026-12-08T09:30:00.000Z');
    expect(formLinkView(parseWireFormLink(base), profile).answeredAt).toBeUndefined();
    expect(() => parseWireFormLink({ ...base, answeredAt: 'yesterday' })).toThrow();
  });

  it('reads in the reader\'s own zone, and is nothing without a time', () => {
    const format = new Formatter({ localeId: 'en', regionCode: 'GB', timeZone: 'Europe/London', currency: 'GBP' });
    expect(receivedWhen(format, '2026-12-08T09:30:00.000Z', null)).toEqual({ date: 'December 8', time: '09:30' });
    expect(receivedWhen(format, '2026-12-08T09:30:00.000Z', 'America/Sao_Paulo')).toEqual({ date: 'December 8', time: '06:30' });
    expect(receivedWhen(format, '2026-12-08T09:30:00.000Z', 'Not/AZone')).toEqual({ date: 'December 8', time: '09:30' });
    expect(receivedWhen(format, undefined, null)).toBeNull();
    expect(receivedWhen(format, 'soon', null)).toBeNull();
  });
});
