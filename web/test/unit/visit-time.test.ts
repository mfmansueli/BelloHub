// F3: the visit line's date and time (plan D1) are in the visit's own time zone when the link carries one, else in
// the professional's; an unknown zone or no start falls back or shows nothing.

import { describe, expect, it } from 'vitest';

import { Formatter } from '../../src/lib/format';
import { visitWhen } from '../../src/routes/form/visitTime';

const START = '2026-12-10T17:00:00.000Z';

function makeFormatter(): Formatter {
  return new Formatter({ localeId: 'en', regionCode: 'BR', timeZone: 'America/Sao_Paulo', currency: 'BRL' });
}

describe('the visit line', () => {
  it('uses the professional\'s time zone when the link has none', () => {
    expect(visitWhen(makeFormatter(), START)?.time).toBe('14:00');
    expect(visitWhen(makeFormatter(), START)?.date).toContain('December 10');
  });

  it('uses the visit\'s own time zone when the link carries one', () => {
    expect(visitWhen(makeFormatter(), START, 'Europe/Lisbon')?.time).toBe('17:00');
    // Past midnight there: the date moves with it.
    expect(visitWhen(makeFormatter(), '2026-12-10T23:30:00.000Z', 'Asia/Tokyo')?.date).toContain('December 11');
  });

  it('falls back to the professional\'s zone for a zone it cannot read, and shows nothing without a start', () => {
    expect(visitWhen(makeFormatter(), START, 'Mars/Olympus')?.time).toBe('14:00');
    expect(visitWhen(makeFormatter(), null)).toBeNull();
    expect(visitWhen(makeFormatter(), 'not a date')).toBeNull();
  });
});
