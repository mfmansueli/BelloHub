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
    expect(pushDelivery(quiet, booking('cancelled'), local(10), { today: true })).toBe('alert');
    expect(pushDelivery(quiet, booking('new'), local(10), { today: true })).toBe('alert');
    expect(pushDelivery(quiet, { kind: 'bookingLate', id: 'b1' }, local(10))).toBe('alert');
  });

  it('makes what comes inside quiet hours passive, the new mailbox item too (D67)', () => {
    const night = prefs({ quietHours: { fromMinutes: 22 * 60, untilMinutes: 7 * 60 } });
    expect(pushDelivery(night, booking('new'), local(23))).toBe('passive');
    expect(pushDelivery(night, { kind: 'waitlist', id: '' }, local(6))).toBe('passive');
    expect(pushDelivery(night, booking('new'), local(8))).toBe('alert');
    expect(pushDelivery(night, { kind: 'mailbox', id: 'i1' }, local(23), { mailboxKind: 'intake' })).toBe('passive');
    expect(pushDelivery(night, { kind: 'mailbox', id: 'i1' }, local(8), { mailboxKind: 'checkin' })).toBe('alert');
  });

  it('only wakes the app for a check-in when her Client check-ins switch is off', () => {
    const off = prefs({ clientCheckIns: false });
    const mailbox: PushMessage = { kind: 'mailbox', id: 'i1' };
    expect(pushDelivery(off, mailbox, local(10), { mailboxKind: 'checkin' })).toBe('silent');
    expect(pushDelivery(off, mailbox, local(10), { mailboxKind: 'intake' })).toBe('alert');
    expect(pushDelivery(undefined, mailbox, local(10), { mailboxKind: 'checkin' })).toBe('alert');
  });

  it('only wakes the app for a client photo, whatever her choices and the hour (D177)', () => {
    const mailbox: PushMessage = { kind: 'mailbox', id: 'i1' };
    const context = { mailboxKind: 'avatar' as const };
    expect(pushDelivery(undefined, mailbox, local(10), context)).toBe('silent');
    expect(pushDelivery(prefs(), mailbox, local(10), context)).toBe('silent');
    expect(pushDelivery(prefs({ quietHours: { fromMinutes: 22 * 60, untilMinutes: 7 * 60 } }), mailbox, local(23), context)).toBe('silent');
    const aps = buildFcmMessage('token-123', { ...mailbox, silent: true });
    expect(aps.data).toEqual({ kind: 'mailbox', id: 'i1' });
    expect(aps.apns?.payload?.aps).toEqual({ contentAvailable: true });
  });

  it('only wakes the app for the address of a home visit, whatever her choices (D236)', () => {
    const mailbox: PushMessage = { kind: 'mailbox', id: 'i1' };
    const context = { mailboxKind: 'address' as const };
    expect(pushDelivery(undefined, mailbox, local(10), context)).toBe('silent');
    expect(pushDelivery(prefs(), mailbox, local(10), context)).toBe('silent');
  });

  it('rings a data request even with Client check-ins off, passive only inside quiet hours (D71)', () => {
    const mailbox: PushMessage = { kind: 'mailbox', id: 'i1' };
    expect(pushDelivery(prefs({ clientCheckIns: false }), mailbox, local(10), { mailboxKind: 'datarequest' })).toBe('alert');
    const night = prefs({ clientCheckIns: false, quietHours: { fromMinutes: 22 * 60, untilMinutes: 7 * 60 } });
    expect(pushDelivery(night, mailbox, local(23), { mailboxKind: 'datarequest' })).toBe('passive');
  });
});

describe('passive, urgent and mailbox push payloads', () => {
  it('rings a new mailbox item with the generic key, wakes the app and says it rang (D67)', () => {
    const message = buildFcmMessage('token-123', { kind: 'mailbox', id: 'item-1' });

    expect(message.data).toEqual({ kind: 'mailbox', id: 'item-1', alerted: '1' });
    expect(message.apns?.headers).toEqual({ 'apns-push-type': 'alert', 'apns-priority': '5' });
    expect(message.apns?.payload?.aps).toEqual({ alert: { locKey: 'push.mailbox.new' }, sound: 'default', contentAvailable: true });
  });

  it('keeps a quiet-hours mailbox alert passive and a switched-off one a plain wake-up', () => {
    const passive = buildFcmMessage('token-123', { kind: 'mailbox', id: 'item-1', passive: true });
    expect(passive.apns?.payload?.aps).toEqual({ alert: { locKey: 'push.mailbox.new' }, contentAvailable: true, 'interruption-level': 'passive' });
    const silent = buildFcmMessage('token-123', { kind: 'mailbox', id: 'item-1', silent: true });
    expect(silent.data).toEqual({ kind: 'mailbox', id: 'item-1' });
    expect(silent.apns?.payload?.aps).toEqual({ contentAvailable: true });
  });

  it('sends a passive alert with no sound and the passive interruption level', () => {
    const aps = buildFcmMessage('token-123', { kind: 'booking', id: 'b1', event: 'new', passive: true }).apns?.payload?.aps;

    // A new booking also wakes the app (JOURNEY-03); passive changes only how it rings.
    expect(aps).toEqual({ alert: { locKey: 'push.booking.new' }, contentAvailable: true, 'interruption-level': 'passive' });
  });

  it('puts the time-sensitive level on the aps dictionary itself, never passive', () => {
    const aps = buildFcmMessage('token-123', { kind: 'bookingLate', id: 'b1', passive: true }).apns?.payload?.aps;

    expect(aps).toEqual({ alert: { locKey: 'push.booking.late' }, sound: 'default', 'interruption-level': 'time-sensitive' });
  });
});
