import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import { instantMs, iso } from '../contracts/common.js';
import * as contract from '../contracts/owner.js';
import { tokenHash, withNewTokenHash } from '../lib/bookingAccess.js';
import { sendBookingEmail } from '../lib/bookingEmails.js';
import { bumpCalendarLock, isOccupied, loadCalendar, loadOccupied, optionsMatch, readCalendarLock, timingFields } from '../lib/calendar.js';
import { ACTIVE_BOOKING_STATUSES } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { profileFor } from '../lib/movedSlug.js';
import { loadOwnedBooking } from '../lib/ownedBooking.js';
import { consumeRate } from '../lib/rateLimit.js';
import { purgeAtFor } from '../lib/rules.js';
import { ms, ts, txReader } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';
import { FieldValue } from 'firebase-admin/firestore';

/**
 * She changes the service of a visit the server knows (WORK-07, Edit visit): a link visit or a hand-added one already
 * on the booking site. The start stays (a time change is `moveBookingByOwner`); the end follows the new length, which
 * must be `serviceMinutes × (1 + guestCount) + add-on minutes` as in `registerManualBooking` (with options,
 * `serviceMinutes` is their minutes added up, D183). The new shape is checked
 * against her calendar (`CONFLICT` when it would overlap), snapshotted, and the client is e-mailed with a fresh
 * personal link. `BOOKING_NOT_ACTIVE` once the visit ended or no longer holds its time.
 */
export const updateBookingByOwner = defineUseCase({
  name: 'updateBookingByOwner',
  access: 'owner',
  ...contract.updateBookingByOwner,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    const now = deps.now();
    const endsAt = instantMs(input.endsAt);
    const timing = input.timing ?? { prepMinutes: 0, cleanupMinutes: 0, processingStartMinutes: 0, processingMinutes: 0 };
    const addOns = input.addOns ?? [];
    const guestCount = input.guestCount ?? 0;
    if (new Set(addOns.map((addOn) => addOn.id)).size !== addOns.length) throw new AppError('INVALID_ARGUMENT', { fields: ['addOns'] });
    if (!optionsMatch(input.serviceOptions, input.serviceMinutes)) {
      throw new AppError('INVALID_ARGUMENT', { fields: ['serviceOptions'] });
    }
    const manageToken = deps.random.token();

    const result = await runTransaction(deps.db, async (tx) => {
      const reader = txReader(tx);
      const booking = await loadOwnedBooking(reader, deps.db, uid, input.bookingId);
      if (!ACTIVE_BOOKING_STATUSES.includes(booking.data.status) || now >= ms(booking.data.endsAt)) {
        throw new AppError('BOOKING_NOT_ACTIVE', { status: booking.data.status });
      }
      const startsAt = ms(booking.data.startsAt);
      const durationMinutes = Math.round((endsAt - startsAt) / 60_000);
      if (endsAt <= startsAt ||
        input.serviceMinutes * (1 + guestCount) + addOns.reduce((total, addOn) => total + addOn.minutes, 0) !== durationMinutes) {
        throw new AppError('INVALID_ARGUMENT', { fields: ['endsAt'] });
      }
      if (timing.processingStartMinutes + timing.processingMinutes > durationMinutes ||
        (timing.processingMinutes === 0 && timing.processingStartMinutes !== 0)) {
        throw new AppError('INVALID_ARGUMENT', { fields: ['timing'] });
      }
      // SEC-01: the same service, length, add-ons, guests and timing change nothing and send nothing.
      const shape = timingFields(timing);
      const old = booking.data;
      const same =
        (input.serviceId ?? old.serviceId) === old.serviceId &&
        input.serviceName === old.serviceName &&
        durationMinutes === old.durationMinutes &&
        guestCount === old.guestCount &&
        JSON.stringify(addOns) === JSON.stringify(old.addOns) &&
        JSON.stringify(input.serviceOptions ?? []) === JSON.stringify(old.serviceOptions ?? []) &&
        (shape.prepMinutes ?? 0) === (old.prepMinutes ?? 0) &&
        (shape.cleanupMinutes ?? 0) === (old.cleanupMinutes ?? 0) &&
        (shape.processingStartMinutes ?? 0) === (old.processingStartMinutes ?? 0) &&
        (shape.processingMinutes ?? 0) === (old.processingMinutes ?? 0);
      if (same) return { unchanged: true as const };
      const profile = (await profileFor(reader, deps.db, booking.data.slug));
      await readCalendarLock(tx, deps.db, uid);
      const calendar = await loadCalendar(reader, deps.db, booking.data.slug);
      if (calendar?.ownerUid !== uid) throw new AppError('NOT_FOUND');
      const occupied = await loadOccupied(reader, deps.db, calendar,
        { start: startsAt - 86_400_000, end: endsAt + 86_400_000 }, now,
        { excludeBookingId: input.bookingId });
      if (isOccupied(occupied, startsAt, endsAt, { durationMinutes, timing },
        calendar.availability?.bufferMinutes ?? 0)) throw new AppError('CONFLICT');
      const mints = booking.data.client.email !== undefined;
      tx.update(booking.ref, {
        ...(mints ? { manageTokenHashes: withNewTokenHash(booking.data.manageTokenHashes, tokenHash(manageToken)) } : {}),
        ...(input.serviceId ? { serviceId: input.serviceId } : {}),
        serviceName: input.serviceName,
        durationMinutes,
        addOns,
        // D183: the new service's options, or none: the old ones belong to the old service.
        serviceOptions: input.serviceOptions ?? FieldValue.delete(),
        guestCount,
        prepMinutes: shape.prepMinutes ?? FieldValue.delete(),
        cleanupMinutes: shape.cleanupMinutes ?? FieldValue.delete(),
        processingStartMinutes: shape.processingStartMinutes ?? FieldValue.delete(),
        processingMinutes: shape.processingMinutes ?? FieldValue.delete(),
        endsAt: ts(endsAt),
        purgeAt: ts(purgeAtFor(endsAt)),
        updatedAt: ts(now)
      });
      bumpCalendarLock(tx, deps.db, uid);
      return {
        booking: { ...booking.data, serviceName: input.serviceName, endsAt: ts(endsAt) },
        name: profile?.displayName ?? '',
        ...(mints ? { manageToken } : {})
      };
    });

    if ('unchanged' in result) return { endsAt: iso(endsAt) };
    await sendBookingEmail(deps, {
      template: 'bookingUpdated',
      booking: result.booking,
      professionalName: result.name,
      ...(result.manageToken ? { manageToken: result.manageToken } : { linkToPage: true })
    });
    deps.log.info('booking.updatedByOwner', { uid, bookingId: input.bookingId });
    return { endsAt: iso(endsAt) };
  }
});
