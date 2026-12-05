// The shape of a stored number (decision B): the only check a link makes, and it never repairs anything.

import { describe, expect, it } from 'vitest';

import { fixtures } from '../../phone-engine/test/load';
import { isCanonicalPhone } from '../../src/lib/phone/shape';
import { whatsAppUrl } from '../../src/lib/whatsapp';

describe('isCanonicalPhone', () => {
  it('answers every shared structure fixture', () => {
    const rows = fixtures.cases.filter((row) => row.kind === 'structure');
    expect(rows.length).toBeGreaterThan(20);
    for (const row of rows) expect(isCanonicalPhone(row.value), row.id).toBe(row.ok);
  });
});

describe('whatsAppUrl', () => {
  it('opens the stored number with the text escaped', () => {
    expect(whatsAppUrl('+5511912345678', 'Oi & tudo?')).toBe('https://wa.me/5511912345678?text=Oi%20%26%20tudo%3F');
  });

  it('keeps a national zero as it is', () => {
    expect(whatsAppUrl('+390612345678', 'x')).toBe('https://wa.me/390612345678?text=x');
  });

  it('makes no link for a number that is not stored as it must be, and never cleans one', () => {
    const bad = [
      undefined, '', '5511912345678', '+55 11 91234-5678', '+5511912345678 ', ' +5511912345678', '+0123456789', '+99912345678',
      '+5511912345678901', '+55119a2345678', '＋5511912345678', '\u{2066}+5511912345678\u{2069}', 'tel:+5511912345678',
    ];
    for (const value of bad) expect(whatsAppUrl(value, 'x'), String(value)).toBeNull();
  });

  it('follows the shared structure fixtures', () => {
    for (const row of fixtures.cases) if (row.kind === 'structure') expect(whatsAppUrl(row.value, 'x') !== null, row.id).toBe(row.ok);
  });
});
