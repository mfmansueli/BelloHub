// Push behind an interface (docs/11 section 7). A message is a KIND and an ID, nothing else: the app resolves the lock
// screen text from a localization key, so a name or a detail can never reach a notification.

export type PushKind = 'booking' | 'bookingLate' | 'bookingConfirmed' | 'rescheduleRequest' | 'waitlist' | 'mailbox' | 'bookingAttempt' | 'keyRequest';

/**
 * What the client did to a booking, so the alert says it (push-messages notes): a new confirmed booking, a request
 * waiting for her approval (also an unverified WhatsApp request, D58), a client's move, a client's cancellation.
 * It is a word from this closed list, never a detail: no name, service or time.
 */
export type BookingPushEvent = 'new' | 'request' | 'moved' | 'cancelled';

export const BOOKING_PUSH_EVENTS: readonly BookingPushEvent[] = ['new', 'request', 'moved', 'cancelled'];

export interface PushMessage {
  kind: PushKind;
  /** A booking, request, waitlist, item, booking-attempt or key-request id; empty when the kind needs none. */
  id: string;
  /** Only for `booking`: what happened. Missing means `new` (the meaning the key had before events existed). */
  event?: BookingPushEvent;
  /**
   * SET-02: inside her quiet hours the alert is passive (no sound, the screen stays dark; it waits in Notification
   * Center). Set by `notifyOwner`, never by a caller.
   */
  passive?: true;
  /**
   * Only a wake-up, no alert (`content-available`): a mailbox item of a kind she switched off (her "Client check-ins"
   * switch), or a client's photo (`avatar`, D177), which never rings. Set by `notifyOwner`, never by a caller.
   */
  silent?: true;
  /**
   * Only for `mailbox` (D188): `signed` says a consent was signed by link, with its own generic words ("A client signed a
   * consent"): never who or which. Absent is the general "Something new from a client".
   */
  mailboxEvent?: 'signed';
}

export interface PushTarget {
  /** The id of the `devices/{uid}/tokens/{id}` document. */
  id: string;
  fcmToken: string;
}

export interface PushResult {
  /** Target ids whose token FCM says is gone; the caller deletes them. */
  invalidTargetIds: string[];
}

export interface PushSender {
  send(targets: PushTarget[], message: PushMessage): Promise<PushResult>;
}

/** An alert: every kind, with the booking kind split by its event. */
export type PushAlert = `booking.${BookingPushEvent}` | Exclude<PushKind, 'booking'> | 'mailbox.signed';

/**
 * The `loc-key` of each alert (API.md section 7). `mailbox` (D67) names the event only, "Something new from a client":
 * the sealed item's kind, sender and content never reach the payload; it also wakes the app to open the item. The app must carry a string
 * for every value here in all fourteen localizations, or iOS shows the raw key on the lock screen: the list is
 * published as `contracts/push-keys.json` (`npm run gen:push-keys`) and the iOS tests check the catalog against it.
 */
export const PUSH_ALERT_KEYS: Record<PushAlert, string> = {
  'booking.new': 'push.booking.new',
  'booking.request': 'push.booking.request',
  'booking.moved': 'push.booking.moved',
  'booking.cancelled': 'push.booking.cancelled',
  bookingLate: 'push.booking.late',
  bookingConfirmed: 'push.booking.clientConfirmed',
  rescheduleRequest: 'push.reschedule.request',
  waitlist: 'push.waitlist.new',
  mailbox: 'push.mailbox.new',
  // D188: a client signed one of her consents by link. The event only: never who or which consent.
  'mailbox.signed': 'push.mailbox.signed',
  // JOURNEY-07 (SV-03): a client she paused tried to book. The event only, like every alert (D67): never who.
  bookingAttempt: 'push.booking.attempt',
  // D346 (K6): a new device wants to open her records. The event only: no model, no number, no place.
  keyRequest: 'push.device.keyRequest'
};

/** The alert a message raises; nil for a wake-up only (`silent`). */
export function pushAlertOf(message: PushMessage): PushAlert | undefined {
  if (message.silent === true) return undefined;
  if (message.kind === 'booking') return `booking.${message.event ?? 'new'}`;
  if (message.kind === 'mailbox' && message.mailboxEvent === 'signed') return 'mailbox.signed';
  return message.kind;
}

/** The sorted, distinct keys of `PUSH_ALERT_KEYS`: the content of `contracts/push-keys.json`. */
export function publishedPushKeys(): string[] {
  return [...new Set(Object.values(PUSH_ALERT_KEYS))].sort();
}

/** The booking events that change her day: the app wakes for them (JOURNEY-03). A request changes nothing yet. */
const WAKING_BOOKING_EVENTS: readonly BookingPushEvent[] = ['new', 'moved', 'cancelled'];

/**
 * Whether the push also wakes the app (`content-available`): a mailbox item, which the app opens and imports, and a
 * booking that was made, moved or cancelled (JOURNEY-03), so the app syncs and plans its "about to start" alerts and
 * Apple Calendar again while it is in the background, and drops the alert of a moved or cancelled visit even when it
 * stays locked. The payload stays a kind, an id and the event word.
 */
export function wakesApp(message: PushMessage): boolean {
  if (message.kind === 'mailbox') return true;
  return message.kind === 'booking' && WAKING_BOOKING_EVENTS.includes(message.event ?? 'new');
}
