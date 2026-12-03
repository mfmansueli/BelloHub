import { describe, expect, it } from 'vitest';

import { asksAreaCode, unbroken } from '../../src/lib/phone/hint';

describe('the line under the phone field', () => {
  it('asks for the area code where people leave it out', () => {
    for (const country of ['AR', 'BR', 'CA', 'MX', 'US']) expect(asksAreaCode(country)).toBe(true);
    expect(asksAreaCode('FR')).toBe(false);
  });

  it('keeps the example in one piece and its digits as they are', () => {
    const example = unbroken('(11) 91234-5678');
    expect(example).not.toContain(' ');
    expect(example.replace(/\D/g, '')).toBe('11912345678');
  });
});
