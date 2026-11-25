// WEB-18: an action on a personal-link page can find the booking changed since the page loaded it (she moved or
// canceled it, the free period ended, the client acted in another tab): the server answers NOT_ALLOWED,
// BOOKING_NOT_ACTIVE or CONFIRMATION_REQUIRED ("notAllowed"). Instead of a dead "This is not available any more", the
// page goes back to Bk-9, which reads the booking again and says it changed. Held in memory only, per token.

import { ApiError } from '../api/errors';

/** Long enough for Bk-9 to read the booking again (it can mount twice on the way); short enough not to linger. */
const SHOWN_FOR_MS = 30_000;

const changedAt = new Map<string, number>();

/** Whether an action failed because the booking is no longer as the page showed it. */
export function isStale(error: unknown): boolean {
  return error instanceof ApiError && error.code === 'notAllowed';
}

export function markChanged(token: string, now = Date.now()): void {
  changedAt.set(token, now);
}

/** True for the Bk-9 that opens right after `markChanged`. */
export function wasChanged(token: string, now = Date.now()): boolean {
  const at = changedAt.get(token);
  if (at === undefined) return false;
  if (now - at <= SHOWN_FOR_MS) return true;
  changedAt.delete(token);
  return false;
}
