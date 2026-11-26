import { describe, expect, it } from 'vitest';

import { ApiError } from '../../src/api/errors';
import { isStale, markChanged, wasChanged } from '../../src/app/staleBooking';

describe('a booking that changed while its page was open (WEB-18)', () => {
  it('reads "not allowed" as stale, and nothing else', () => {
    expect(isStale(new ApiError('notAllowed', 400))).toBe(true);
    expect(isStale(new ApiError('slotTaken', 400))).toBe(false);
    expect(isStale(new Error('x'))).toBe(false);
  });

  it('tells the Bk-9 that opens next, for a short while, per token', () => {
    markChanged('t1', 1_000);

    expect(wasChanged('t1', 2_000)).toBe(true);
    expect(wasChanged('t2', 2_000)).toBe(false);
    expect(wasChanged('t1', 1_000 + 31_000)).toBe(false);
    expect(wasChanged('t1', 2_000)).toBe(false);
  });
});
