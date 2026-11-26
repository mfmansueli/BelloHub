import type { Message } from 'firebase-admin/messaging';

import type { PushMessage } from './PushSender.js';
import { PUSH_ALERT_KEYS, pushAlertOf, wakesApp } from './PushSender.js';

/**
 * The FCM message for one device. Pure, so a test can assert that nothing but a kind, an id and a localization key
 * is ever sent. The alert carries `loc-key` (the SDK's `locKey`) and NO `loc-args`: no name can be interpolated on
 * the server, and the app resolves the text in the user's language. A booking push also carries `data.event` (a word
 * from a closed list, ignored by apps that predate it); the tap routing still reads only `kind` and `id`.
 *
 * A mailbox push (D67) is a visible alert that also wakes the app (`content-available`) and carries
 * `data.alerted: "1"`: the app then knows this item already rang and raises no local alert of its own for it. A wake-up
 * only (`silent`, her switch for that kind is off) is a background push with no `alerted`. A booking made, moved or
 * cancelled also wakes the app (JOURNEY-03, `wakesApp`), with no `alerted`: that flag is the mailbox's.
 */
export function buildFcmMessage(token: string, message: PushMessage): Message {
  const data: Record<string, string> = { kind: message.kind, id: message.id };
  if (message.kind === 'booking') data.event = message.event ?? 'new';
  const alert = pushAlertOf(message);
  if (alert === undefined) {
    return {
      token,
      data,
      apns: {
        headers: { 'apns-push-type': 'background', 'apns-priority': '5' },
        payload: { aps: { contentAvailable: true } }
      }
    };
  }
  const wakes = wakesApp(message);
  if (message.kind === 'mailbox') data.alerted = '1';
  const urgent = message.kind === 'bookingLate';
  const passive = message.passive === true && !urgent;
  return {
    token,
    data,
    apns: {
      headers: { 'apns-push-type': 'alert', 'apns-priority': urgent ? '10' : '5' },
      payload: {
        aps: {
          alert: { locKey: PUSH_ALERT_KEYS[alert] },
          // Inside her quiet hours (SET-02): no sound, and `passive` keeps the screen dark; it waits in the list.
          ...(passive ? {} : { sound: 'default' }),
          ...(wakes ? { contentAvailable: true } : {}),
          // `interruption-level` is an aps key of its own (the SDK copies unknown aps keys as they are). A client
          // running late is urgent and ignores quiet hours (docs/05 NotificationPrefs).
          ...(urgent ? { 'interruption-level': 'time-sensitive' } : {}),
          ...(passive ? { 'interruption-level': 'passive' } : {})
        }
      }
    }
  };
}
