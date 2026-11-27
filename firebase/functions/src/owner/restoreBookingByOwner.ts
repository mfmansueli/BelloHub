import { FieldValue } from 'firebase-admin/firestore';

import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { OWNER_RESTORE_MINUTES, RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import { tokenHash, withNewTokenHash } from '../lib/bookingAccess.js';
import { sendBookingEmail } from '../lib/bookingEmails.js';
import { bookingOffer, bumpCalendarLock, isOccupied, loadCalendar, loadOccupied, readCalendarLock } from '../lib/calendar.js';
import { withoutMark, writeContact } from '../lib/contacts.js';
import type { BookingDoc, ContactDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { profileFor } from '../lib/movedSlug.js';
import { loadOwnedBooking } from '../lib/ownedBooking.js';
import { consumeRate } from '../lib/rateLimit.js';
import { dataOf, ms, msOpt, refs, ts, txReader } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

const RESTORE_MS = OWNER_RESTORE_MINUTES * 60_000;

/**
 * WORK-06: whether her own cancellation of this booking can still be undone now: she cancelled it, or recorded in the
 * app that the client asked (JOURNEY-02, `recordedByOwner`), never a cancel the client made on the page; less than
 * `OWNER_RESTORE_MINUTES` ago, and the visit has not ended. Pure: `now` is a parameter.
 */
export function canRestore(
  booking: Pick<BookingDoc, 'status' | 'cancelledAt' | 'endsAt' | 'recordedByOwner'>,
  now: number
): boolean {
  const hers = booking.status === 'cancelledByPro' || (booking.status === 'cancelledByClient' && booking.recordedByOwner === true);
  if (!hers) return false;
  const cancelledAt = msOpt(booking.cancelledAt);
  if (cancelledAt === undefined || now < cancelledAt || now - cancelledAt > RESTORE_MS) return false;
  return now < ms(booking.endsAt);
}

/**
 * She undoes her cancellation of a link visit right after it (WORK-06): the booking is confirmed again when its time
 * is still free (`CONFLICT` otherwise: someone took it), and the client, who had the cancellation e-mail, gets a
 * "your appointment is back on" e-mail with a fresh personal link (the same five-link cap). `BOOKING_NOT_ACTIVE` when
 * it is not her own cancellation, too old, or the visit has ended.
 */
export const restoreBookingByOwner = defineUseCase({
  name: 'restoreBookingByOwner',
  access: 'owner',
  ...contract.restoreBookingByOwner,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    const now = deps.now();
    const manageToken = deps.random.token();

    const result = await runTransaction(deps.db, async (tx) => {
      const reader = txReader(tx);
      const booking = await loadOwnedBooking(reader, deps.db, uid, input.bookingId);
      if (booking.data.status === 'confirmed') return { restored: false as const };
      if (!canRestore(booking.data, now)) throw new AppError('BOOKING_NOT_ACTIVE', { status: booking.data.status });
      const profile = (await profileFor(reader, deps.db, booking.data.slug));
      await readCalendarLock(tx, deps.db, uid);
      const startsAt = ms(booking.data.startsAt);
      const endsAt = ms(booking.data.endsAt);
      const calendar = await loadCalendar(reader, deps.db, booking.data.slug);
      if (calendar?.ownerUid !== uid) throw new AppError('NOT_FOUND');
      const occupied = await loadOccupied(reader, deps.db, calendar,
        { start: startsAt - 86_400_000, end: endsAt + 86_400_000 }, now,
        { excludeBookingId: input.bookingId });
      if (isOccupied(occupied, startsAt, endsAt, bookingOffer(booking.data),
        calendar.availability?.bufferMinutes ?? 0)) throw new AppError('CONFLICT');
      // A client cancel she recorded (JOURNEY-02) sent no e-mail, so its undo sends none either, and the late mark it
      // may have left on the contact goes with it.
      const recorded = booking.data.status === 'cancelledByClient';
      if (recorded) {
        const contact = dataOf<ContactDoc>(await reader.doc(refs(deps.db).contact(uid, booking.data.phoneHash)));
        const markId = `lc_${booking.id}`;
        if (contact?.marks.some((mark) => mark.id === markId)) {
          writeContact(tx, refs(deps.db), uid, booking.data.phoneHash, contact, { marks: withoutMark(contact.marks, markId) }, now);
        }
      }
      const mints = !recorded && booking.data.client.email !== undefined;
      tx.update(booking.ref, {
        ...(mints ? { manageTokenHashes: withNewTokenHash(booking.data.manageTokenHashes, tokenHash(manageToken)) } : {}),
        status: 'confirmed',
        cancelledBy: FieldValue.delete(),
        cancelledAt: FieldValue.delete(),
        cancelReason: FieldValue.delete(),
        isLateCancellation: FieldValue.delete(),
        recordedByOwner: FieldValue.delete(),
        updatedAt: ts(now)
      });
      bumpCalendarLock(tx, deps.db, uid);
      return {
        restored: true as const,
        recorded,
        booking: { ...booking.data, status: 'confirmed' as const },
        name: profile?.displayName ?? '',
        ...(mints ? { manageToken } : {})
      };
    });

    if (result.restored) {
      if (!result.recorded) {
        await sendBookingEmail(deps, {
          template: 'bookingRestored',
          booking: result.booking,
          professionalName: result.name,
          ...(result.manageToken ? { manageToken: result.manageToken } : { linkToPage: true })
        });
      }
      deps.log.info('booking.restored', { uid, bookingId: input.bookingId });
    }
    return { status: 'confirmed' as const };
  }
});
