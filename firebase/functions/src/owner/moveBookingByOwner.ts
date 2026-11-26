import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import { instantMs, iso } from '../contracts/common.js';
import * as contract from '../contracts/owner.js';
import { tokenHash, withNewTokenHash } from '../lib/bookingAccess.js';
import { sendBookingEmail } from '../lib/bookingEmails.js';
import { bookingOffer, bumpCalendarLock, isOccupied, loadCalendar, loadOccupied, readCalendarLock } from '../lib/calendar.js';
import type { PublicProfileDoc } from '../lib/docs.js';
import { ACTIVE_BOOKING_STATUSES } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { loadOwnedBooking } from '../lib/ownedBooking.js';
import { closeOpenRequest, readOpenRequest } from '../lib/openRequest.js';
import { consumeRate } from '../lib/rateLimit.js';
import { purgeAtFor } from '../lib/rules.js';
import { dataOf, refs, ts, txReader } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';
import { FieldValue } from 'firebase-admin/firestore';

/**
 * She moves a booking that came from the link. Her own rules are not checked (she may work outside her hours when she
 * chooses to); the client is told by email, with one more manage token (the same five-link cap) so the e-mail carries
 * her exact link to change or cancel. The move updates the retention date with the visit.
 */
export const moveBookingByOwner = defineUseCase({
  name: 'moveBookingByOwner',
  access: 'owner',
  ...contract.moveBookingByOwner,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    const now = deps.now();
    const startsAt = instantMs(input.startsAt);
    const manageToken = deps.random.token();

    const result = await runTransaction(deps.db, async (tx) => {
      const reader = txReader(tx);
      const booking = await loadOwnedBooking(reader, deps.db, uid, input.bookingId);
      if (!ACTIVE_BOOKING_STATUSES.includes(booking.data.status)) {
        throw new AppError('BOOKING_NOT_ACTIVE', { status: booking.data.status });
      }
      const profile = dataOf<PublicProfileDoc>(await reader.doc(refs(deps.db).profile(booking.data.slug)));
      await readCalendarLock(tx, deps.db, uid);

      const endsAt = startsAt + booking.data.durationMinutes * 60_000;
      const calendar = await loadCalendar(reader, deps.db, booking.data.slug);
      if (calendar?.ownerUid !== uid) throw new AppError('NOT_FOUND');
      const occupied = await loadOccupied(reader, deps.db, calendar,
        { start: startsAt - 86_400_000, end: endsAt + 86_400_000 }, now,
        { excludeBookingId: input.bookingId });
      if (isOccupied(occupied, startsAt, endsAt, bookingOffer(booking.data),
        calendar.availability?.bufferMinutes ?? 0)) throw new AppError('CONFLICT');
      const openRequest = await readOpenRequest(reader, deps.db, input.bookingId);
      const mints = booking.data.client.email !== undefined;
      tx.update(booking.ref, {
        ...(mints ? { manageTokenHashes: withNewTokenHash(booking.data.manageTokenHashes, tokenHash(manageToken)) } : {}),
        startsAt: ts(startsAt),
        endsAt: ts(endsAt),
        purgeAt: ts(purgeAtFor(endsAt)),
        clientConfirmedAt: FieldValue.delete(),
        lateByMinutes: FieldValue.delete(),
        lateReportedAt: FieldValue.delete(),
        reminderSentAt: FieldValue.delete(),
        updatedAt: ts(now)
      });
      closeOpenRequest(tx, openRequest, now);
      bumpCalendarLock(tx, deps.db, uid);
      return {
        booking: { ...booking.data, startsAt: ts(startsAt), endsAt: ts(endsAt) },
        name: profile?.displayName ?? '',
        endsAt,
        ...(mints ? { manageToken } : {})
      };
    });

    await sendBookingEmail(deps, {
      template: 'bookingMoved',
      booking: result.booking,
      professionalName: result.name,
      ...(result.manageToken ? { manageToken: result.manageToken } : { linkToPage: true })
    });
    return { startsAt: iso(startsAt), endsAt: iso(result.endsAt) };
  }
});
