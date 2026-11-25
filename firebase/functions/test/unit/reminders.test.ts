import { Timestamp } from 'firebase-admin/firestore';
import { describe, expect, it } from 'vitest';

import { reminderDueAt, reminderEmailDue } from '../../src/jobs/sendReminders.js';
import type { BookingStatus } from '../../src/lib/docs.js';

const START = Date.parse('2026-10-03T13:00:00.000Z');
const DUE = reminderDueAt(START, 'America/Sao_Paulo', 18);

function booking(over: { status?: BookingStatus; email?: string; createdAt?: number; reminded?: boolean } = {}) {
  return {
    status: over.status ?? 'confirmed',
    startsAt: Timestamp.fromMillis(START),
    createdAt: Timestamp.fromMillis(over.createdAt ?? DUE - 3 * 86_400_000),
    timeZoneID: 'America/Sao_Paulo',
    client: 'email' in over ? (over.email === undefined ? {} : { email: over.email }) : { email: 'a@example.com' },
    ...(over.reminded === true ? { reminderSentAt: Timestamp.fromMillis(DUE) } : {})
  };
}

describe('reminderEmailDue (D62-4)', () => {
  it('is due from the reminder hour of the day before until the visit starts', () => {
    expect(reminderEmailDue(booking(), 18, DUE - 1)).toBe(false);
    expect(reminderEmailDue(booking(), 18, DUE)).toBe(true);
    expect(reminderEmailDue(booking(), 18, START - 1)).toBe(true);
    expect(reminderEmailDue(booking(), 18, START)).toBe(false);
  });

  it('is never due twice, without an address, for anything but a confirmed visit, or when booked after the hour', () => {
    expect(reminderEmailDue(booking({ reminded: true }), 18, DUE)).toBe(false);
    expect(reminderEmailDue(booking({ email: undefined }), 18, DUE)).toBe(false);
    for (const status of ['pendingApproval', 'cancelledByClient', 'cancelledByPro', 'declined', 'noShow'] as const) {
      expect(reminderEmailDue(booking({ status }), 18, DUE), status).toBe(false);
    }
    expect(reminderEmailDue(booking({ createdAt: DUE + 1 }), 18, DUE + 60_000)).toBe(false);
  });
});
