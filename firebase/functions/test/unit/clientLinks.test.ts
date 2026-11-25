import { Timestamp } from 'firebase-admin/firestore';
import { describe, expect, it } from 'vitest';

import { canMintLink, checkInAvailable } from '../../src/lib/bookingAccess.js';
import type { BookingStatus } from '../../src/lib/docs.js';

const HOUR = 3_600_000;
const START = Date.UTC(2026, 9, 2, 13, 0);
const END = START + HOUR;
const PURGE = END + 7 * 24 * HOUR;

function booking(status: BookingStatus) {
  return { status, endsAt: Timestamp.fromMillis(END), purgeAt: Timestamp.fromMillis(PURGE) };
}

describe('canMintLink (WEB-03)', () => {
  it('gives a request its link only until the visit ends', () => {
    expect(canMintLink(booking('pendingApproval'), START - HOUR)).toBe(true);
    expect(canMintLink(booking('pendingApproval'), END)).toBe(false);
  });

  it('gives a confirmed or completed visit its link after it ended, until the link lapses', () => {
    for (const status of ['confirmed', 'completed'] as const) {
      expect(canMintLink(booking(status), START - HOUR), status).toBe(true);
      expect(canMintLink(booking(status), END + 2 * 24 * HOUR), status).toBe(true);
      expect(canMintLink(booking(status), PURGE - 1), status).toBe(true);
      expect(canMintLink(booking(status), PURGE), status).toBe(false);
    }
  });

  it('never gives a cancelled, declined or missed visit a link', () => {
    for (const status of ['cancelledByClient', 'cancelledByPro', 'declined', 'noShow'] as const) {
      expect(canMintLink(booking(status), START - HOUR), status).toBe(false);
      expect(canMintLink(booking(status), END + HOUR), status).toBe(false);
    }
  });
});

describe('checkInAvailable (RECORDS-TREATMENT-03)', () => {
  it('opens the check-in page after a visit that took place, until its links lapse', () => {
    for (const status of ['confirmed', 'completed'] as const) {
      expect(checkInAvailable(booking(status), END - 1), status).toBe(false);
      expect(checkInAvailable(booking(status), END), status).toBe(true);
      expect(checkInAvailable(booking(status), PURGE - 1), status).toBe(true);
      expect(checkInAvailable(booking(status), PURGE), status).toBe(false);
    }
  });

  it('keeps it closed for a request and for cancelled, declined or missed visits', () => {
    for (const status of ['pendingApproval', 'cancelledByClient', 'cancelledByPro', 'declined', 'noShow'] as const) {
      expect(checkInAvailable(booking(status), END + HOUR), status).toBe(false);
    }
  });
});
