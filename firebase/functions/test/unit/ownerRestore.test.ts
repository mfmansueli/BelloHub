import { Timestamp } from 'firebase-admin/firestore';
import { describe, expect, it } from 'vitest';

import { cancelEmailGoes } from '../../src/owner/cancelBookingByOwner.js';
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

  it('JOURNEY-02: restores a client cancel she recorded in the app, never one the client made', () => {
    expect(canRestore({ ...booking('cancelledByClient'), recordedByOwner: true }, cancelledAt + MINUTE)).toBe(true);
    expect(canRestore({ ...booking('cancelledByClient'), recordedByOwner: false }, cancelledAt + MINUTE)).toBe(false);
  });
});

describe('cancelEmailGoes (JOURNEY-02)', () => {
  const startsAt = { startsAt: Timestamp.fromMillis(Date.UTC(2026, 9, 3, 13, 0)) };
  it('e-mails her own cancel of a visit still ahead only', () => {
    expect(cancelEmailGoes('professional', startsAt, cancelledAt)).toBe(true);
    expect(cancelEmailGoes('client', startsAt, cancelledAt)).toBe(false);
    expect(cancelEmailGoes('professional', startsAt, Date.UTC(2026, 9, 3, 13, 0))).toBe(false);
    expect(cancelEmailGoes('professional', startsAt, Date.UTC(2026, 9, 4, 9, 0))).toBe(false);
  });
});
