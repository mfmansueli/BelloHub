import { defineUseCase, ownerUid } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/owner.js';
import { bookingOffer, bumpCalendarLock, isOccupied, loadCalendar, loadOccupied, readCalendarLock } from '../lib/calendar.js';
import type { BookingStatus } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { loadOwnedBooking } from '../lib/ownedBooking.js';
import { consumeRate } from '../lib/rateLimit.js';
import { ms, ts, txReader } from '../lib/store.js';
import { runTransaction } from '../lib/tx.js';

export type CloseOutcome = 'completed' | 'noShow' | 'reopened';
export type ClosedStatus = 'completed' | 'noShow' | 'confirmed';

/** The states her close may start from: a visit that was on (confirmed) or one she already closed (a correction). */
const CLOSABLE: readonly BookingStatus[] = ['confirmed', 'completed', 'noShow'];

/**
 * JOURNEY-04 (API.md 6.3): the status a close leaves, or null when the booking is not one she can close
 * (`pendingApproval`, cancelled, declined: `BOOKING_NOT_ACTIVE`). Pure. `completed` and `noShow` take a visit that
 * was on or already closed, at any time (she knows whether it happened; she may correct one into the other);
 * `reopened` puts a closed visit back to `confirmed`, and an already `confirmed` one stays (a replay).
 */
export function closedStatus(current: BookingStatus, outcome: CloseOutcome): ClosedStatus | null {
  if (!CLOSABLE.includes(current)) return null;
  return outcome === 'reopened' ? 'confirmed' : outcome;
}

/**
 * JOURNEY-04: her close of a link visit (API.md section 6.3), so the client's page says what she decided instead of
 * reading "completed" from the clock, and opens the check-in only after a visit she closed as completed. Only the
 * booking's `status` and `updatedAt` are written: nothing from the visit or her client's file (docs/06). The client's
 * no-show count stays with `markNoShow` (per phone); a `noShow` here is the visit's state only, and `reopened` never
 * removes a mark. No e-mail and no push (`lastClientAction` is untouched). Idempotent: the same outcome again answers
 * the same status without writing.
 */
export const closeBookingByOwner = defineUseCase({
  name: 'closeBookingByOwner',
  access: 'owner',
  ...contract.closeBookingByOwner,
  async handle(deps, input, ctx) {
    const uid = ownerUid(ctx);
    await consumeRate(deps, 'ownerCalls', uid, RATE.ownerCalls);
    const now = deps.now();

    const status = await runTransaction(deps.db, async (tx) => {
      const reader = txReader(tx);
      const booking = await loadOwnedBooking(reader, deps.db, uid, input.bookingId);
      // Past its links the booking is as good as gone (the purge job removes it): the same answer as an unknown id.
      if (now >= ms(booking.data.purgeAt)) throw new AppError('NOT_FOUND');
      const next = closedStatus(booking.data.status, input.outcome);
      if (next === null) throw new AppError('BOOKING_NOT_ACTIVE', { status: booking.data.status });
      if (next === booking.data.status) return next;
      const endsAt = ms(booking.data.endsAt);
      // A reopened visit that has not ended holds its time again, so it must still be free: a closed visit stops
      // holding it (only confirmed and requested bookings occupy the calendar), and someone may have booked it since.
      const holdsAgain = next === 'confirmed' && now < endsAt;
      if (holdsAgain) {
        await readCalendarLock(tx, deps.db, uid);
        const startsAt = ms(booking.data.startsAt);
        const calendar = await loadCalendar(reader, deps.db, booking.data.slug);
        if (calendar?.ownerUid !== uid) throw new AppError('NOT_FOUND');
        const occupied = await loadOccupied(reader, deps.db, calendar,
          { start: startsAt - 86_400_000, end: endsAt + 86_400_000 }, now,
          { excludeBookingId: input.bookingId });
        if (isOccupied(occupied, startsAt, endsAt, bookingOffer(booking.data),
          calendar.availability?.bufferMinutes ?? 0)) throw new AppError('CONFLICT');
      }
      tx.update(booking.ref, { status: next, updatedAt: ts(now) });
      // Her page's free times change whenever a visit that has not ended stops or starts holding its time.
      if (now < endsAt) bumpCalendarLock(tx, deps.db, uid);
      return next;
    });

    deps.log.info('booking.closed', { uid, bookingId: input.bookingId, decision: input.outcome });
    return { status };
  }
});
