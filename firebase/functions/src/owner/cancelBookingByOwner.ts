import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import { sendBookingEmail } from '../lib/bookingEmails.js';
import { withMark, writeContact } from '../lib/contacts.js';
import type { BookingDoc, ContactDoc } from '../lib/docs.js';
import { ACTIVE_BOOKING_STATUSES } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { profileFor } from '../lib/movedSlug.js';
import { loadOwnedBooking } from '../lib/ownedBooking.js';
import { closeOpenRequest, readOpenRequest } from '../lib/openRequest.js';
import { consumeRate } from '../lib/rateLimit.js';
import { isLateCancellation } from '../lib/rules.js';
import { dataOf, ms, refs, ts, txReader } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

/**
 * JOURNEY-02: the cancel e-mail goes only for a visit still ahead that she cancels herself. When the client asked her
 * (by message, by phone), the client knows already and is never told "she canceled"; a visit whose time has passed
 * (she closes it from Visits to close) gets no e-mail at all. Pure: `now` is a parameter.
 */
export function cancelEmailGoes(by: 'professional' | 'client', booking: Pick<BookingDoc, 'startsAt'>, now: number): boolean {
  return by === 'professional' && now < ms(booking.startsAt);
}

/**
 * She cancels a booking that came from the link. Her own cancel never counts against the client (D13): `cancelledBy`
 * is "professional" and `isLateCancellation` stays false; the client is told by e-mail when she gave one and the visit
 * is still ahead. With `by: "client"` she records that the client asked (JOURNEY-02): the booking is
 * `cancelledByClient`, late by the policy copied onto the booking, and a late cancel is marked on the contact when that
 * booking's no-show policy counts it, as the client's own cancel on the page does (`token/cancelBooking.ts`). It is
 * not a client action (`lastClientAction`), so nothing is pushed back to her; `recordedByOwner` keeps her undo
 * (`restoreBookingByOwner`) open.
 */
export const cancelBookingByOwner = defineUseCase({
  name: 'cancelBookingByOwner',
  access: 'owner',
  ...contract.cancelBookingByOwner,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    const now = deps.now();
    const reason = input.reason?.length ? input.reason : undefined;
    const by = input.by ?? 'professional';
    const r = refs(deps.db);

    const result = await runTransaction(deps.db, async (tx) => {
      const reader = txReader(tx);
      const booking = await loadOwnedBooking(reader, deps.db, uid, input.bookingId);
      if (!ACTIVE_BOOKING_STATUSES.includes(booking.data.status)) {
        throw new AppError('BOOKING_NOT_ACTIVE', { status: booking.data.status });
      }
      const profile = (await profileFor(reader, deps.db, booking.data.slug));
      // Every read comes before the first write (Firestore transactions).
      const openRequest = await readOpenRequest(reader, deps.db, booking.id);
      if (by === 'client') {
        const isLate = isLateCancellation(booking.data.policy, ms(booking.data.startsAt), now);
        const contact = dataOf<ContactDoc>(await reader.doc(r.contact(uid, booking.data.phoneHash)));
        tx.update(booking.ref, {
          status: 'cancelledByClient',
          cancelledBy: 'client',
          cancelledAt: ts(now),
          isLateCancellation: isLate,
          recordedByOwner: true,
          ...(reason ? { cancelReason: reason } : {}),
          updatedAt: ts(now)
        });
        const policy = booking.data.noShowPolicy;
        const lateCounts = policy ? policy.isOn && policy.lateCancelCounts : true;
        if (isLate && lateCounts) {
          const marks = withMark(contact?.marks, { id: `lc_${booking.id}`, at: now, kind: 'lateCancel' });
          writeContact(tx, r, uid, booking.data.phoneHash, contact, { marks }, now);
        }
      } else {
        tx.update(booking.ref, {
          status: 'cancelledByPro',
          cancelledBy: 'professional',
          cancelledAt: ts(now),
          isLateCancellation: false,
          ...(reason ? { cancelReason: reason } : {}),
          updatedAt: ts(now)
        });
      }
      closeOpenRequest(tx, openRequest, now);
      return { booking: booking.data, name: profile?.displayName ?? '' };
    });

    if (cancelEmailGoes(by, result.booking, now)) {
      await sendBookingEmail(deps, {
        template: 'bookingCancelled',
        booking: result.booking,
        professionalName: result.name,
        linkToPage: true
      });
    }
    return { status: 'cancelled' as const };
  }
});
