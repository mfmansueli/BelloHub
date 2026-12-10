import type { DocumentReference, DocumentSnapshot } from 'firebase-admin/firestore';

import type { Deps } from '../app/Deps.js';
import type { RateLimit } from '../config/limits.js';
import { keyedHash } from './crypto.js';
import { AppError } from './errors.js';
import type { RateDoc } from './docs.js';
import { refs, ts } from './store.js';

/**
 * Sliding-window counter (docs/11 section 6, SEC-27): a counter per fixed window, and a call is weighed against the
 * calls of this window plus the share of the previous window that still falls inside the last `windowSeconds`. A fixed
 * window let twice the limit through around its edge; this lets at most the limit through in any window-long stretch
 * (to within rounding). The subject (an IP hash, a phone, a token) goes into a keyed hash, so the counter documents hold
 * no personal data and cannot be linked back to a person without the pepper. Throws RATE_LIMITED with
 * `retryAfterSeconds` once the limit is reached. A counter document lives until the window after its own has ended.
 */
export async function consumeRate(deps: Deps, scope: string, subject: string, rate: RateLimit): Promise<void> {
  await consumeRatesTogether(deps, [{ scope, subject, rate }]);
}

interface RateWindow {
  ref: DocumentReference;
  previousRef: DocumentReference;
  windowStart: number;
  windowEnd: number;
  windowMs: number;
}

function rateWindow(deps: Deps, scope: string, subject: string, rate: RateLimit, now: number): RateWindow {
  const windowMs = rate.windowSeconds * 1000;
  const windowIndex = Math.floor(now / windowMs);
  const keyOf = (index: number) => keyedHash(deps.pepper, 'rate', `${scope}|${subject}|${index}`).slice(0, 40);
  return {
    ref: refs(deps.db).rate(keyOf(windowIndex)),
    previousRef: refs(deps.db).rate(keyOf(windowIndex - 1)),
    windowStart: windowIndex * windowMs,
    windowEnd: (windowIndex + 1) * windowMs,
    windowMs
  };
}

/**
 * The calls that count now: this window's, plus the previous window's weighed by how much of it is still in reach. A
 * call fits while it, counted too, stays within the limit (`fits`).
 */
function weighed(window: RateWindow, current: number, previous: number, now: number): number {
  const stillInReach = 1 - (now - window.windowStart) / window.windowMs;
  return current + previous * stillInReach;
}

function fits(window: RateWindow, limit: number, current: number, previous: number, now: number): boolean {
  return weighed(window, current, previous, now) + 1 <= limit;
}

/** Seconds until one more call fits, if nobody calls meanwhile. */
function secondsUntilRoom(window: RateWindow, limit: number, current: number, previous: number, now: number): number {
  let wait = window.windowEnd - now;
  if (current + 1 <= limit && previous > 0) {
    // It fits once the previous window's share drops to what is left of the limit after this window's calls.
    const fraction = 1 - (limit - 1 - current) / previous;
    wait = Math.min(wait, window.windowStart + fraction * window.windowMs - now);
  } else if (current + 1 > limit) {
    // From the next window on, this window is the previous one: room once its share drops to the limit less one.
    wait = window.windowEnd + (1 - (limit - 1) / current) * window.windowMs - now;
  }
  return Math.max(1, Math.ceil(wait / 1000));
}

/**
 * Whether the allowance of this subject is used up right now, without spending any (SEC-10: a lock that is counted
 * elsewhere, on failures). A plain read.
 */
export async function rateSpent(deps: Deps, scope: string, subject: string, rate: RateLimit): Promise<boolean> {
  const now = deps.now();
  const window = rateWindow(deps, scope, subject, rate, now);
  const [current, previous] = await deps.db.getAll(window.ref, window.previousRef);
  return !fits(window, rate.limit, countOf(current), countOf(previous), now);
}

function countOf(snapshot: DocumentSnapshot | undefined): number {
  return snapshot?.exists ? (snapshot.data() as RateDoc).count : 0;
}

/**
 * Applies several limits in one transaction (one read of every counter, one commit), checked in the order given: the
 * first that is exceeded stops the call with its own `retryAfterSeconds` and `onRefused(scope)`, and then no counter
 * is spent. On the e-mail code path this replaces five transactions in a row (about ten round trips) with one
 * (WEB-2, 2026-11-29: "Send verification code" took seconds).
 */
export async function consumeRatesTogether(
  deps: Deps,
  limits: readonly { scope: string; subject: string; rate: RateLimit }[],
  onRefused?: (scope: string) => void
): Promise<void> {
  const now = deps.now();
  const windows = limits.map((limit) => ({ ...limit, ...rateWindow(deps, limit.scope, limit.subject, limit.rate, now) }));
  await deps.db.runTransaction(async (tx) => {
    const snapshots = await tx.getAll(...windows.flatMap((window) => [window.ref, window.previousRef]));
    const counts = windows.map((_, index) => ({ current: countOf(snapshots[2 * index]), previous: countOf(snapshots[2 * index + 1]) }));
    windows.forEach((window, index) => {
      const { current, previous } = counts[index] ?? { current: 0, previous: 0 };
      if (!fits(window, window.rate.limit, current, previous, now)) {
        onRefused?.(window.scope);
        throw new AppError('RATE_LIMITED', { retryAfterSeconds: secondsUntilRoom(window, window.rate.limit, current, previous, now) });
      }
    });
    windows.forEach((window, index) => {
      const next = (counts[index]?.current ?? 0) + 1;
      tx.set(window.ref, { count: next, expiresAt: ts(window.windowEnd + window.windowMs + 60_000) } satisfies RateDoc);
    });
  });
}

/** Applies several limits in order; the first that is exceeded stops the call. */
export async function consumeRates(
  deps: Deps,
  limits: readonly { scope: string; subject: string; rate: RateLimit }[]
): Promise<void> {
  for (const { scope, subject, rate } of limits) {
    await consumeRate(deps, scope, subject, rate);
  }
}
