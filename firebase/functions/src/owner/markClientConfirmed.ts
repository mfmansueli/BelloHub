import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import { iso } from '../contracts/common.js';
import * as contract from '../contracts/owner.js';
import { AppError } from '../lib/errors.js';
import { loadOwnedBooking } from '../lib/ownedBooking.js';
import { consumeRate } from '../lib/rateLimit.js';
import { ms, msOpt, ts, txReader } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

/**
 * D62-8 "She confirmed": the client said yes to her (on WhatsApp, in person) and she marks it in the app, so the
 * client's own page shows the visit as confirmed, exactly as if the client had tapped "Yes, I will be there". Only a
 * confirmed visit of hers that has not ended. Idempotent: a visit already confirmed keeps its first instant. It is her
 * action, not the client's, so `lastClientAction` is left alone and no push goes back to her own phone.
 */
export const markClientConfirmed = defineUseCase({
  name: 'markClientConfirmed',
  access: 'owner',
  ...contract.markClientConfirmed,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    const now = deps.now();

    const confirmedAt = await runTransaction(deps.db, async (tx) => {
      const booking = await loadOwnedBooking(txReader(tx), deps.db, uid, input.bookingId);
      if (booking.data.status !== 'confirmed' || now >= ms(booking.data.endsAt)) {
        throw new AppError('BOOKING_NOT_ACTIVE', { status: booking.data.status });
      }
      const existing = msOpt(booking.data.clientConfirmedAt);
      if (existing !== undefined) return existing;
      tx.update(booking.ref, { clientConfirmedAt: ts(now), confirmedBy: 'professional', updatedAt: ts(now) });
      return now;
    });
    deps.log.info('booking.confirmedByOwner', { uid, bookingId: input.bookingId });
    return { clientConfirmedAt: iso(confirmedAt) };
  }
});
