import { Timestamp } from 'firebase-admin/firestore';
import { describe, expect, it } from 'vitest';

import { canRestore } from '../../src/owner/restoreBookingByOwner.js';

const MINUTE = 60_000;
const cancelledAt = Date.UTC(2026, 9, 1, 15, 0);
const endsAt = Date.UTC(2026, 9, 3, 14, 0);
const booking = (status: 'cancelledByPro' | 'cancelledByClient' | 'confirmed', at: number | null = cancelledAt) => ({
  status,
  cancelledAt: at === null ? undefined : Timestamp.fromMillis(at),
  endsAt: Timestamp.fromMillis(endsAt)
});

describe('canRestore (WORK-06)', () => {
  it('allows her own cancellation for an hour, while the visit has not ended', () => {
    expect(canRestore(booking('cancelledByPro'), cancelledAt + 5 * MINUTE)).toBe(true);
    expect(canRestore(booking('cancelledByPro'), cancelledAt + 60 * MINUTE)).toBe(true);
    expect(canRestore(booking('cancelledByPro'), cancelledAt + 61 * MINUTE)).toBe(false);
  });

  it("never restores the client's cancellation, an open booking, an undated one or one whose visit ended", () => {
    expect(canRestore(booking('cancelledByClient'), cancelledAt + MINUTE)).toBe(false);
    expect(canRestore(booking('confirmed'), cancelledAt + MINUTE)).toBe(false);
    expect(canRestore(booking('cancelledByPro', null), cancelledAt + MINUTE)).toBe(false);
    expect(canRestore(booking('cancelledByPro', endsAt - MINUTE), endsAt)).toBe(false);
    expect(canRestore(booking('cancelledByPro'), cancelledAt - MINUTE)).toBe(false);
  });
});
