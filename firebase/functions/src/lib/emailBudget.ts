// SEC-01: the project's e-mail budget (D77: Resend's free plan sends 100 a day for the whole project). Every e-mail the
// server sends passes here first. Codes and booking e-mails share one daily count, and booking e-mails may use only
// part of it, so a busy day of confirmations (or one signed-in account aiming registerManualBooking at strangers) never
// leaves clients without the codes they need to book. On top: a cap per recipient (any kind) and the per-professional
// caps of config/limits.ts. A refused e-mail is logged (`email.budgetReached` once the project share is gone, else
// `email.capped`); every sent one logs `email.sent`, the count the D77 alert watches.

import type { Deps } from '../app/Deps.js';
import type { RateLimit } from '../config/limits.js';
import { RATE } from '../config/limits.js';
import { isAppError } from './errors.js';
import { consumeRate, consumeRatesTogether } from './rateLimit.js';

/** The share of the day's budget kept for e-mail codes: booking e-mails may use the rest. */
export const CODE_RESERVE_SHARE = 0.3;

const PROJECT = 'project';
const perDay = (limit: number): RateLimit => ({ limit, windowSeconds: 86_400 });

/** The project's daily counters for a budget: every e-mail counts in `total`, booking e-mails also in `booking`. */
export function projectRates(budget: number): { total: RateLimit; booking: RateLimit } {
  return { total: perDay(budget), booking: perDay(Math.floor(budget * (1 - CODE_RESERVE_SHARE))) };
}

/**
 * Spends one e-mail code from the budgets; throws RATE_LIMITED (with `retryAfterSeconds`) when one is used up. The
 * caller's own per-IP, per-address and per-professional limits come first, so a script pays before the project does.
 */
export async function spendCodeEmail(deps: Deps, input: { ownerUid: string; emailHash: string; ipHash: string }): Promise<void> {
  // One transaction for the five counters, in this order (a refused call spends none of them): the client waits on
  // this path, and five transactions in a row cost about ten Firestore round trips.
  await consumeRatesTogether(
    deps,
    [
      { scope: 'emailCodeIp', subject: input.ipHash, rate: RATE.emailCodeIp },
      { scope: 'emailCodeEmail', subject: input.emailHash, rate: RATE.emailCodeEmail },
      { scope: 'emailCodeOwner', subject: input.ownerUid, rate: RATE.emailCodeOwnerDay },
      { scope: 'emailRecipient', subject: input.emailHash, rate: RATE.emailRecipientDay },
      { scope: 'emailProject', subject: PROJECT, rate: projectRates(deps.settings.emailDailyBudget).total },
    ],
    (scope) => {
      if (scope === 'emailProject') deps.log.warn('email.budgetReached', { kind: 'code' });
    }
  );
}

/** Spends one booking e-mail; false (logged) when a budget is used up: a booking never fails for its e-mail (D31). */
export async function spendBookingEmail(deps: Deps, input: { ownerUid: string; emailHash: string }): Promise<boolean> {
  const rates = projectRates(deps.settings.emailDailyBudget);
  try {
    await consumeRate(deps, 'bookingEmailOwner', input.ownerUid, RATE.bookingEmailOwnerDay);
    await consumeRate(deps, 'emailRecipient', input.emailHash, RATE.emailRecipientDay);
  } catch (error) {
    if (!isAppError(error)) throw error;
    deps.log.warn('email.capped', { ownerUid: input.ownerUid });
    return false;
  }
  try {
    await spendProject(deps, 'booking', rates.booking, 'emailProjectBooking');
    await spendProject(deps, 'booking', rates.total);
    return true;
  } catch (error) {
    if (!isAppError(error)) throw error;
    return false;
  }
}

async function spendProject(deps: Deps, kind: 'code' | 'booking', rate: RateLimit, scope = 'emailProject'): Promise<void> {
  try {
    await consumeRate(deps, scope, PROJECT, rate);
  } catch (error) {
    if (isAppError(error)) deps.log.warn('email.budgetReached', { kind });
    throw error;
  }
}
