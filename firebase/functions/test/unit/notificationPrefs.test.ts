import { Timestamp } from 'firebase-admin/firestore';
import { describe, expect, it } from 'vitest';

import { inQuietHours, isToday, localMinuteOfDay, pushDelivery } from '../../src/lib/notificationPrefs.js';
import type { NotificationPrefsDoc } from '../../src/lib/notificationPrefs.js';
import { buildFcmMessage } from '../../src/push/fcmMessage.js';
import type { PushMessage } from '../../src/push/PushSender.js';

const ZONE = 'America/Sao_Paulo'; // UTC-3, no daylight saving
const local = (hour: number, minute = 0) => Date.UTC(2026, 9, 1, hour + 3, minute);

function prefs(over: Partial<NotificationPrefsDoc> = {}): NotificationPrefsDoc {
  return { newBookings: true, cancellations: true, timeZoneID: ZONE, updatedAt: Timestamp.fromMillis(0), ...over };
}

describe('quiet hours (SET-02)', () => {
  it('reads the minute of her day in her time zone', () => {
    expect(localMinuteOfDay(local(22, 30), ZONE)).toBe(22 * 60 + 30);
    expect(localMinuteOfDay(local(0, 5), ZONE)).toBe(5);
  });

  it('holds a window across midnight, and a window inside one day', () => {
    const night = { fromMinutes: 22 * 60, untilMinutes: 7 * 60 };
    expect(inQuietHours(night, ZONE, local(23))).toBe(true);
    expect(inQuietHours(night, ZONE, local(6, 59))).toBe(true);
    expect(inQuietHours(night, ZONE, local(7))).toBe(false);
    expect(inQuietHours(night, ZONE, local(21, 59))).toBe(false);
    const lunch = { fromMinutes: 12 * 60, untilMinutes: 13 * 60 };
    expect(inQuietHours(lunch, ZONE, local(12, 30))).toBe(true);
    expect(inQuietHours(lunch, ZONE, local(13))).toBe(false);
  });

  it('is never quiet without a window or with an empty one', () => {
    expect(inQuietHours(undefined, ZONE, local(23))).toBe(false);
    expect(inQuietHours({ fromMinutes: 600, untilMinutes: 600 }, ZONE, local(10))).toBe(false);
  });

  it('tells a visit today from one tomorrow in the visit time zone', () => {
    expect(isToday(local(18), ZONE, local(9))).toBe(true);
    expect(isToday(local(18) + 86_400_000, ZONE, local(9))).toBe(false);
  });
});

describe('pushDelivery (SET-02)', () => {
  const booking = (event: PushMessage['event']): PushMessage => ({ kind: 'booking', id: 'b1', ...(event ? { event } : {}) });

  it('sends everything as before when she never chose', () => {
    expect(pushDelivery(undefined, booking('new'), local(23))).toBe('alert');
    expect(pushDelivery(undefined, booking('cancelled'), local(23))).toBe('alert');
  });

  it('skips a new booking and a cancellation she switched off, never a request, a move or a confirmation', () => {
    const off = prefs({ newBookings: false, cancellations: false });
    expect(pushDelivery(off, booking('new'), local(10))).toBe('skip');
    expect(pushDelivery(off, booking(undefined), local(10))).toBe('skip');
    expect(pushDelivery(off, booking('cancelled'), local(10))).toBe('skip');
    expect(pushDelivery(off, booking('request'), local(10))).toBe('alert');
    expect(pushDelivery(off, booking('moved'), local(10))).toBe('alert');
    expect(pushDelivery(off, { kind: 'bookingConfirmed', id: 'b1' }, local(10))).toBe('alert');
    expect(pushDelivery(off, { kind: 'rescheduleRequest', id: 'r1' }, local(10))).toBe('alert');
  });

  it('always rings for a visit today and for a client running late, even off and inside quiet hours', () => {
    const quiet = prefs({ newBookings: false, cancellations: false, quietHours: { fromMinutes: 0, untilMinutes: 1439 } });
    expect(pushDelivery(quiet, booking('cancelled'), local(10), true)).toBe('alert');
    expect(pushDelivery(quiet, booking('new'), local(10), true)).toBe('alert');
    expect(pushDelivery(quiet, { kind: 'bookingLate', id: 'b1' }, local(10))).toBe('alert');
  });

  it('makes what comes inside quiet hours passive, and leaves the silent mailbox push alone', () => {
    const night = prefs({ quietHours: { fromMinutes: 22 * 60, untilMinutes: 7 * 60 } });
    expect(pushDelivery(night, booking('new'), local(23))).toBe('passive');
    expect(pushDelivery(night, { kind: 'waitlist', id: '' }, local(6))).toBe('passive');
    expect(pushDelivery(night, booking('new'), local(8))).toBe('alert');
    expect(pushDelivery(night, { kind: 'mailbox', id: 'i1' }, local(23))).toBe('alert');
  });
});

describe('passive and urgent push payloads', () => {
  it('sends a passive alert with no sound and the passive interruption level', () => {
    const aps = buildFcmMessage('token-123', { kind: 'booking', id: 'b1', event: 'new', passive: true }).apns?.payload?.aps;

    expect(aps).toEqual({ alert: { locKey: 'push.booking.new' }, 'interruption-level': 'passive' });
  });

  it('puts the time-sensitive level on the aps dictionary itself, never passive', () => {
    const aps = buildFcmMessage('token-123', { kind: 'bookingLate', id: 'b1', passive: true }).apns?.payload?.aps;

    expect(aps).toEqual({ alert: { locKey: 'push.booking.late' }, sound: 'default', 'interruption-level': 'time-sensitive' });
  });
});
