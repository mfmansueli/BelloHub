import { defineUseCase } from '../app/UseCase.js';
import { RATE } from '../config/limits.js';
import * as contract from '../contracts/public.js';
import { checkInAvailable, findBookingByToken, tokenHash } from '../lib/bookingAccess.js';
import type { AccountDoc, ContactDoc, IntakeFormDoc } from '../lib/docs.js';
import { AppError } from '../lib/errors.js';
import { profileFor } from '../lib/movedSlug.js';
import { proAllowed } from '../lib/proPlan.js';
import { consumeRates } from '../lib/rateLimit.js';
import { intakeIsCurrent } from '../lib/rules.js';
import { dataOf, msOpt, plainReader, refs } from '../lib/store.js';

/**
 * What the browser needs to seal a form (docs/10 section 5, docs/06 section 3.5): the questions, the professional's
 * PUBLIC key, only a flag for "already completed within 12 months", and whether the check-in page is open now
 * (`checkInAvailable`: after the visit, until its links lapse). Nothing about the client. G7 (D200): her consent to
 * sign after the health form, her own words, only while she has Pro (`proAllowed`); a `consent` map left in an
 * older document (before D55) is never returned.
 */
export const getFormContext = defineUseCase({
  name: 'getFormContext',
  access: 'token',
  ...contract.getFormContext,
  async handle(deps, input, ctx) {
    await consumeRates(deps, [
      { scope: 'tokenCalls', subject: tokenHash(input.token), rate: RATE.tokenCallsToken },
      { scope: 'tokenIp', subject: ctx.ipHash, rate: RATE.tokenCallsIp }
    ]);
    const now = deps.now();
    const r = refs(deps.db);
    const { id, data: booking } = await findBookingByToken(plainReader, deps.db, input.token, now);
    const [formSnap, profile, contactSnap, accountSnap] = await Promise.all([
      r.intakeForm(booking.ownerUid).get(),
      profileFor(plainReader, deps.db, booking.slug),
      r.contact(booking.ownerUid, booking.phoneHash).get(),
      r.account(booking.ownerUid).get()
    ]);
    const form = dataOf<IntakeFormDoc>(formSnap);
    if (!form || !profile) throw new AppError('NOT_FOUND');
    const contact = dataOf<ContactDoc>(contactSnap);
    return {
      bookingId: id,
      professional: { displayName: profile.displayName },
      formVersion: form.formVersion,
      template: form.template,
      inboxKey: profile.inboxKey,
      intakeCompletedWithinMonths: intakeIsCurrent(msOpt(contact?.lastIntakeAt), now),
      checkIn: { available: checkInAvailable(booking, now) },
      ...(form.signConsent !== undefined && proAllowed(deps, dataOf<AccountDoc>(accountSnap), now) ? { consent: form.signConsent } : {})
    };
  }
});
