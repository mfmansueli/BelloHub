import { defineUseCase } from '../app/UseCase.js';
import { MAX_RANGE_DAYS, RATE } from '../config/limits.js';
import * as contract from '../contracts/public.js';
import { resolveOffer } from '../lib/calendar.js';
import { AppError } from '../lib/errors.js';
import { findPreviewByToken, previewCalendar, previewTokenHash } from '../lib/pagePreview.js';
import { consumeRates } from '../lib/rateLimit.js';
import { isPagePaused, slotDays } from '../lib/slotDays.js';
import { daysBetween } from '../lib/time.js';

/**
 * D280 (BB12): the times her draft would offer, computed exactly as `getSlots` computes the published page's (her
 * draft hours, breaks, days off, buffer, notice and her own busy times), with her real bookings and holds still taken.
 * Times only: nothing about who holds them. Nothing can be held or booked from a preview.
 */
export const getPreviewSlots = defineUseCase({
  name: 'getPreviewSlots',
  access: 'token',
  ...contract.getPreviewSlots,
  async handle(deps, input, ctx) {
    const now = deps.now();
    await consumeRates(deps, [
      { scope: 'tokenCalls', subject: previewTokenHash(input.token), rate: RATE.tokenCallsToken },
      { scope: 'slots', subject: ctx.ipHash, rate: RATE.slotsIp }
    ]);
    const days = daysBetween(input.from, input.to);
    if (days < 0 || days + 1 > MAX_RANGE_DAYS) throw new AppError('INVALID_ARGUMENT', { fields: ['to'] });

    const calendar = previewCalendar(await findPreviewByToken(deps.db, input.token, now));
    const offer = resolveOffer(calendar.profile, input);
    return slotDays(deps, calendar, offer, input, isPagePaused(calendar, now), now);
  }
});
