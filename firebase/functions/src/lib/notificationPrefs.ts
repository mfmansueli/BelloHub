import type { Timestamp } from 'firebase-admin/firestore';

import type { PushMessage } from '../push/PushSender.js';
import { localDateOf, offsetMinutesAt } from './time.js';

/**
 * SET-02: the choices her app sends with `setNotificationPrefs` (accounts/{uid}.notificationPrefs). Owner-written on
 * purpose: they only decide what reaches her own phone. Absent means the defaults: every alert, no quiet hours.
 */
export interface NotificationPrefsDoc {
  /** A new confirmed booking from her page. A request that waits for her answer is never skipped. */
  newBookings: boolean;
  /** A client's cancellation. One for a visit today is never skipped. */
  cancellations: boolean;
  /** Her quiet hours, in minutes from local midnight in `timeZoneID`; `from` after `until` crosses midnight. */
  quietHours?: { fromMinutes: number; untilMinutes: number };
  /** The time zone of her iPhone when she chose them: quiet hours are her own night. */
  timeZoneID: string;
  updatedAt: Timestamp;
}

/** What one push becomes: not sent, a normal alert, or a passive one (no sound, no lit screen: it waits in the list). */
export type PushDelivery = 'skip' | 'alert' | 'passive';

/** Minutes from local midnight of the instant `ms` in `timeZone`. */
export function localMinuteOfDay(ms: number, timeZone: string): number {
  const local = ms + offsetMinutesAt(ms, timeZone) * 60_000;
  const day = 86_400_000;
  return Math.floor((((local % day) + day) % day) / 60_000);
}

/** Whether `now` falls inside her quiet hours. An empty window (from = until) is never quiet. */
export function inQuietHours(window: NotificationPrefsDoc['quietHours'], timeZone: string, now: number): boolean {
  if (!window || window.fromMinutes === window.untilMinutes) return false;
  const minute = localMinuteOfDay(now, timeZone);
  return window.fromMinutes < window.untilMinutes
    ? minute >= window.fromMinutes && minute < window.untilMinutes
    : minute >= window.fromMinutes || minute < window.untilMinutes;
}

/** Whether a visit starting at `startsAt` is on the same local day as `now` (the visit's time zone). */
export function isToday(startsAt: number, timeZone: string, now: number): boolean {
  return localDateOf(startsAt, timeZone) === localDateOf(now, timeZone);
}

/**
 * How a push reaches her (SET-02). Never skipped or quieted: the silent mailbox push (it carries no alert), a client
 * running late, and anything about a visit today (`today`: a booking, a request, a move or a cancellation for today
 * rings at any hour, because it changes the day she is working). Otherwise "New bookings" off skips a new confirmed
 * booking, "Cancellations" off skips a client's cancellation; a request, a move, a confirmation, a reschedule request
 * and the waitlist always come. Inside her quiet hours what comes is passive. Pure: `now` is a parameter.
 */
export function pushDelivery(prefs: NotificationPrefsDoc | undefined, message: PushMessage, now: number, today = false): PushDelivery {
  if (message.kind === 'mailbox' || message.kind === 'bookingLate') return 'alert';
  if (message.kind === 'booking' && today) return 'alert';
  if (!prefs) return 'alert';
  if (message.kind === 'booking') {
    const event = message.event ?? 'new';
    if (event === 'new' && !prefs.newBookings) return 'skip';
    if (event === 'cancelled' && !prefs.cancellations) return 'skip';
  }
  return inQuietHours(prefs.quietHours, prefs.timeZoneID, now) ? 'passive' : 'alert';
}
