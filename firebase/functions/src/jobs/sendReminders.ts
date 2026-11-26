import { FieldValue } from 'firebase-admin/firestore';
import type { DocumentReference } from 'firebase-admin/firestore';

import type { Deps } from '../app/Deps.js';
import { withNewTokenHash, tokenHash } from '../lib/bookingAccess.js';
import { sendBookingEmail } from '../lib/bookingEmails.js';
import type { AvailabilityDoc, BookingDoc } from '../lib/docs.js';
import { profileFor } from '../lib/movedSlug.js';
import { dataOf, ms, plainReader, refs, ts } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';
import { addDays, instantAtLocal, localDateOf } from '../lib/time.js';

const LOOKAHEAD_MS = 48 * 3_600_000;
const MAX_PER_RUN = 300;
const DEFAULT_REMINDER_HOUR = 18;

export interface ReminderReport {
  skipped: boolean;
  sent: number;
  failed: number;
}

/**
 * The instant a reminder is due: `hourLocal` o'clock the day before the visit, in the professional's time zone (D31,
 * docs/10 section 9: 18:00 the day before by default). Pure, so it is table-tested across daylight-saving days.
 */
export function reminderDueAt(startsAt: number, timeZoneID: string, hourLocal: number): number {
  const visitDay = localDateOf(startsAt, timeZoneID);
  return instantAtLocal(addDays(visitDay, -1), hourLocal * 60, timeZoneID);
}

function timeOfDay(instant: number, timeZone: string, locale: string): string {
  return new Intl.DateTimeFormat(locale, { hour: 'numeric', minute: '2-digit', timeZone }).format(new Date(instant));
}

function dateTime(instant: number, timeZone: string, locale: string): string {
  return new Intl.DateTimeFormat(locale, {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
    hour: 'numeric',
    minute: '2-digit',
    timeZone
  }).format(new Date(instant));
}

/**
 * D62-4: whether a booking gets its reminder e-mail at `now`. Only a confirmed visit with an e-mail address, not yet
 * reminded (a move clears `reminderSentAt`, so the new time is reminded again), once the reminder hour of the day
 * before has come and before the visit starts. A booking made after that hour gets none: its confirmation just went
 * out. Pure, so the table is tested.
 */
export function reminderEmailDue(
  booking: Pick<BookingDoc, 'status' | 'reminderSentAt' | 'startsAt' | 'createdAt' | 'timeZoneID'> & { client: { email?: string } },
  hourLocal: number,
  now: number
): boolean {
  if (booking.status !== 'confirmed' || booking.reminderSentAt || !booking.client.email) return false;
  const startsAt = ms(booking.startsAt);
  const dueAt = reminderDueAt(startsAt, booking.timeZoneID, hourLocal);
  return now >= dueAt && now < startsAt && ms(booking.createdAt) < dueAt;
}

/**
 * Marks the reminder as sent and adds the token of the link it carries, in one transaction, before anything goes out:
 * two runs at once (or a retry of the job) cannot both claim it, so a visit gets one reminder. Re-checks the stored
 * booking, so a cancellation or a move since the query wins. Returns false when there is nothing to send any more.
 */
async function claimReminder(deps: Deps, ref: DocumentReference, startsAt: number, token: string, now: number): Promise<boolean> {
  return runTransaction(deps.db, async (tx) => {
    const current = dataOf<BookingDoc>(await tx.get(ref));
    if (current?.status !== 'confirmed' || current.reminderSentAt || ms(current.startsAt) !== startsAt) return false;
    tx.update(ref, {
      manageTokenHashes: withNewTokenHash(current.manageTokenHashes, tokenHash(token)),
      reminderSentAt: ts(now),
      updatedAt: ts(now)
    });
    return true;
  });
}

/**
 * The client's reminder the day before (D31, D62-4). With WhatsApp automation on and configured it goes through
 * WhatsApp; otherwise (v1: no company, no WhatsApp API) it is an e-mail to the address she booked with, with her
 * personal link and where she works, in her language and the professional's time zone. The personal link needs a
 * token and the server stores only hashes, so each reminder mints one more valid link for that booking (at most five
 * stay valid). Best effort, like every booking e-mail: a failed send is released so a later run tries again.
 */
export async function runReminders(deps: Deps, now: number = deps.now()): Promise<ReminderReport> {
  const viaWhatsApp = deps.settings.whatsAppAutomation && deps.messenger.whatsAppAvailable;
  if (!viaWhatsApp && !deps.messenger.emailAvailable) return { skipped: true, sent: 0, failed: 0 };
  const r = refs(deps.db);
  const upcoming = await r
    .bookings()
    .where('startsAt', '>', ts(now))
    .where('startsAt', '<=', ts(now + LOOKAHEAD_MS))
    .limit(MAX_PER_RUN)
    .get();

  const hourByOwner = new Map<string, number>();
  const nameBySlug = new Map<string, string>();
  let sent = 0;
  let failed = 0;
  for (const snapshot of upcoming.docs) {
    const booking = snapshot.data() as BookingDoc;
    if (booking.status !== 'confirmed' || booking.reminderSentAt) continue;
    if (!viaWhatsApp && !booking.client.email) continue;

    let hour = hourByOwner.get(booking.ownerUid);
    if (hour === undefined) {
      hour = dataOf<AvailabilityDoc>(await r.availability(booking.ownerUid).get())?.reminderHourLocal ?? DEFAULT_REMINDER_HOUR;
      hourByOwner.set(booking.ownerUid, hour);
    }
    const startsAt = ms(booking.startsAt);
    if (viaWhatsApp ? now < reminderDueAt(startsAt, booking.timeZoneID, hour) : !reminderEmailDue(booking, hour, now)) continue;

    let profileName = nameBySlug.get(booking.slug);
    if (profileName === undefined) {
      profileName = (await profileFor(plainReader, deps.db, booking.slug))?.displayName ?? '';
      nameBySlug.set(booking.slug, profileName);
    }
    const token = deps.random.token();
    if (!(await claimReminder(deps, snapshot.ref, startsAt, token, now))) continue;
    let delivered: boolean;
    try {
      if (viaWhatsApp) {
        await deps.messenger.sendWhatsApp({
          template: 'reminder',
          to: booking.client.phone,
          locale: booking.client.locale,
          parameters: {
            name: booking.client.name,
            time: timeOfDay(startsAt, booking.timeZoneID, booking.client.locale),
            service: booking.serviceName,
            professional: profileName,
            deadline: dateTime(startsAt - booking.policy.freeWindowHours * 3_600_000, booking.timeZoneID, booking.client.locale),
            link: `${deps.settings.webBaseUrl}/m/${token}`
          }
        });
        delivered = true;
      } else {
        delivered = await sendBookingEmail(deps, { template: 'bookingReminder', booking, professionalName: profileName, manageToken: token });
      }
    } catch {
      delivered = false;
    }
    if (delivered) {
      sent += 1;
    } else {
      failed += 1;
      // Released for a later run. The extra token stays valid like any other of the five.
      await snapshot.ref.update({ reminderSentAt: FieldValue.delete() }).catch(() => undefined);
    }
  }
  deps.log.info('reminders.done', { job: 'sendReminders', sent, failed });
  return { skipped: false, sent, failed };
}
