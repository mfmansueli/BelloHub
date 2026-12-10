import { defineUseCase } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import { iso } from '../contracts/common.js';
import * as contract from '../contracts/public.js';
import { findBookingByToken, tokenHash, unproven } from '../lib/bookingAccess.js';
import { clientActions } from '../lib/clientActions.js';
import type { BusinessLocationDoc, ContactDoc, IntakeFormDoc, RescheduleRequestDoc } from '../lib/docs.js';
import { ACTIVE_BOOKING_STATUSES } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { profileFor } from '../lib/movedSlug.js';
import { consumeRates } from '../lib/rateLimit.js';
import { shownLocation } from '../lib/location.js';
import { intakeIsCurrent, lateCancelCounts } from '../lib/rules.js';
import { dataOf, ms, msOpt, plainReader, refs } from '../lib/store.js';

/**
 * The management page (Bk-9): the booking, the rules it was made under (D47: the booking's own snapshot, not the page's
 * current policy) and what the client may do right now.
 */
export const getBooking = defineUseCase({
  name: 'getBooking',
  access: 'token',
  ...contract.getBooking,
  async handle(deps, input, ctx) {
    await consumeRates(deps, [
      { scope: 'tokenCalls', subject: tokenHash(input.token), rate: RATE.tokenCallsToken },
      { scope: 'tokenIp', subject: ctx.ipHash, rate: RATE.tokenCallsIp }
    ]);
    const now = deps.now();
    const r = refs(deps.db);
    const { id, data: booking } = await findBookingByToken(plainReader, deps.db, input.token, now);
    const [profile, contactSnap, intakeSnap, requestSnap, locationSnap] = await Promise.all([
      // D62-10: a booking made under an address she left reads the page that address leads to now.
      profileFor(plainReader, deps.db, booking.slug),
      r.contact(booking.ownerUid, booking.phoneHash).get(),
      r.intakeForm(booking.ownerUid).get(),
      r.rescheduleRequest(id).get(),
      r.businessLocation(booking.ownerUid).get()
    ]);
    if (!profile) throw new AppError('NOT_FOUND');
    const contact = dataOf<ContactDoc>(contactSnap);
    // JOURNEY-16: a request is shown only while its visit is active and still at the time it asked to move from.
    const stored = dataOf<RescheduleRequestDoc>(requestSnap);
    const request =
      stored && ACTIVE_BOOKING_STATUSES.includes(booking.status) && ms(stored.currentStart) === ms(booking.startsAt) ? stored : undefined;
    const actions = clientActions(booking, now);
    const confirmedAt = msOpt(booking.clientConfirmedAt);
    const intakePublished = dataOf<IntakeFormDoc>(intakeSnap) !== undefined;
    // Where she works: for a confirmed booking, or for anyone when she put it on her page (lib/location.ts).
    const location = shownLocation(dataOf<BusinessLocationDoc>(locationSnap), booking);

    return {
      bookingId: id,
      // JOURNEY-04: `completed` only after her close (closeBookingByOwner); a past visit she has not closed stays
      // `confirmed`, so the page never reads "Completed" from the clock.
      status: booking.status,
      phase: actions.phase,
      slug: booking.slug,
      professional: {
        displayName: profile.displayName,
        ...(profile.businessName ? { businessName: profile.businessName } : {}),
        ...(profile.whatsappE164 ? { whatsappE164: profile.whatsappE164 } : {})
      },
      service: { id: booking.serviceId, name: booking.serviceName },
      ...(booking.serviceOptions && booking.serviceOptions.length > 0
        ? { serviceOptions: booking.serviceOptions.map(({ id, name, minutes }) => ({ id, name, minutes })) }
        : {}),
      ...(booking.package ? { package: { sessions: booking.package.sessions, intervalWeeks: booking.package.intervalWeeks } } : {}),
      addOns: booking.addOns,
      guestCount: booking.guestCount,
      startsAt: iso(ms(booking.startsAt)),
      endsAt: iso(ms(booking.endsAt)),
      durationMinutes: booking.durationMinutes,
      timeZoneID: booking.timeZoneID,
      serverTime: iso(now),
      client: { name: booking.client.name },
      contact: { hasEmail: Boolean(booking.client.email), hasPhone: booking.client.phone.length > 0 },
      policy: booking.policy,
      rulesText: booking.rulesText ?? profile.rulesText,
      lateCancelCounts: lateCancelCounts(booking.noShowPolicy),
      ...(booking.noShowPolicy?.isOn ? { noShowLimit: booking.noShowPolicy.limit } : {}),
      actions: {
        cancel: actions.cancel,
        reschedule: actions.reschedule,
        isInsideFreeWindow: actions.isInsideFreeWindow,
        hoursUntilStart: actions.hoursUntilStart,
        cancellationWouldBeLate: actions.cancellationWouldBeLate,
        canConfirmPresence: actions.canConfirmPresence,
        canReportLate: actions.canReportLate
      },
      ...(confirmedAt !== undefined ? { clientConfirmedAt: iso(confirmedAt) } : {}),
      ...(booking.lateByMinutes !== undefined ? { lateByMinutes: booking.lateByMinutes } : {}),
      rescheduleCount: booking.rescheduleCount,
      ...(request && (request.status === 'pending' || request.status === 'declined')
        ? { pendingReschedule: { requestedStart: iso(ms(request.requestedStart)), status: request.status } }
        : {}),
      // SEC-09: not for a WhatsApp request she has not answered: the form is taken only once she approves it.
      intakeRequired: intakePublished && !unproven(booking) && !intakeIsCurrent(msOpt(contact?.lastIntakeAt), now),
      ...(location ? { location } : {}),
      ...(booking.atClientHome ? { atClientHome: true as const } : {}),
      tokenExpiresAt: iso(ms(booking.purgeAt))
    };
  }
});
