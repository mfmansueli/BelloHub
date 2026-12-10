import type { Timestamp } from 'firebase-admin/firestore';

import type { PushMessage } from '../push/PushSender.js';
import type { MailboxKind } from './docs.js';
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
  /** D66-3 / D67: her "Client check-ins" switch. Off, a new check-in only wakes the app (no alert); a data request still
   * rings (D71). Absent means on. */
  clientCheckIns?: boolean;
  /** Her quiet hours, in minutes from local midnight in `timeZoneID`; `from` after `until` crosses midnight. */
  quietHours?: { fromMinutes: number; untilMinutes: number };
  /** The time zone of her iPhone when she chose them: quiet hours are her own night. */
  timeZoneID: string;
  updatedAt: Timestamp;
}

/**
 * What one push becomes: not sent, a normal alert, a passive one (no sound, no lit screen: it waits in the list), or a
 * wake-up with no alert (`silent`, only a mailbox push: the app must still collect the item).
 */
export type PushDelivery = 'skip' | 'alert' | 'passive' | 'silent';

/** What the caller knows about the push beyond its kind: a visit today, the kind of a new mailbox item. */
export interface PushContext {
  today?: boolean;
  mailboxKind?: MailboxKind;
  /** D346: the device that caused the push (a new device asking for her key) is not told about itself. */
  exceptDeviceId?: string;
}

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
 * How a push reaches her (SET-02). Never skipped or quieted: a client running late, and anything about a visit today
 * (`today`: a booking, a request, a move or a cancellation for today rings at any hour, because it changes the day she
 * is working). Otherwise "New bookings" off skips a new confirmed booking, "Cancellations" off skips a client's
 * cancellation; a request, a move, a confirmation, a reschedule request and the waitlist always come. A new mailbox
 * item (D67) always wakes the app; a check-in with her "Client check-ins" off rings nothing (`silent`), while a data
 * request rings whatever that switch says (D71: it starts a legal deadline). A client's photo (`avatar`, D177) never
 * rings: it only wakes the app; nor does a photo or a file sent with a form answer (D188), whose answer rings once, nor
 * the address of a home visit (D236), which comes with its booking or its move. A
 * consent signed by link rings with its own generic words (`mailbox.signed`). Inside her quiet hours what comes is
 * passive. Pure: `now` is a parameter.
 */
export function pushDelivery(prefs: NotificationPrefsDoc | undefined, message: PushMessage, now: number, context: PushContext = {}): PushDelivery {
  if (message.kind === 'bookingLate') return 'alert';
  // D346: a new device asking for her key always rings, whatever her switches and quiet hours say: it is about her
  // records, and only she can approve or refuse it within its 10 minutes.
  if (message.kind === 'keyRequest') return 'alert';
  if (message.kind === 'booking' && context.today === true) return 'alert';
  if (message.kind === 'mailbox' && context.mailboxKind === 'checkin' && prefs?.clientCheckIns === false) return 'silent';
  // D177: a client's photo of herself is not worth a ring (D67 notice levels): it only wakes the app, at any hour.
  if (message.kind === 'mailbox' && context.mailboxKind === 'avatar') return 'silent';
  // D236: the address of a home visit comes with the booking or its move, which ring on their own.
  if (message.kind === 'mailbox' && context.mailboxKind === 'address') return 'silent';
  // D188: each photo or file of a form answer only wakes the app; the answer that comes last rings once for all of them.
  if (message.kind === 'mailbox' && (context.mailboxKind === 'formPhoto' || context.mailboxKind === 'formFile')) return 'silent';
  if (!prefs) return 'alert';
  if (message.kind === 'booking') {
    const event = message.event ?? 'new';
    if (event === 'new' && !prefs.newBookings) return 'skip';
    if (event === 'cancelled' && !prefs.cancellations) return 'skip';
  }
  return inQuietHours(prefs.quietHours, prefs.timeZoneID, now) ? 'passive' : 'alert';
}
