import { describe, expect, it } from 'vitest';

import { isEmail, maskEmail } from '../../src/lib/email';

describe('e-mail', () => {
  it('is masked enough to recognise it', () => {
    expect(maskEmail('anna@mail.com')).toBe('a***@mail.com');
    expect(maskEmail('nope')).toBe('nope');
  });

  it('accepts an address and refuses the rest', () => {
    expect(isEmail(' anna@mail.com ')).toBe(true);
    for (const text of ['', 'anna', 'anna@mail', 'a b@mail.com']) expect(isEmail(text)).toBe(false);
  });
});
