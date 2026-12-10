import type { Deps } from '../app/Deps.js';
import type { RateLimit } from '../config/limits.js';
import { keyedHash } from './crypto.js';
import { AppError } from './errors.js';
import type { RateDoc } from './docs.js';
import { refs, ts } from './store.js';

/**
 * Fixed-window counter (docs/11 section 6). The subject (an IP hash, a phone, a token) goes into a keyed hash, so the
 * counter documents hold no personal data and cannot be linked back to a person without the pepper.
 * Throws RATE_LIMITED with `retryAfterSeconds` once the limit is passed. Documents expire with their window.
 */
export async function consumeRate(deps: Deps, scope: string, subject: string, rate: RateLimit): Promise<void> {
  const now = deps.now();
  const { ref, windowEnd } = rateWindow(deps, scope, subject, rate, now);

  await deps.db.runTransaction(async (tx) => {
    const snapshot = await tx.get(ref);
    const count = snapshot.exists ? (snapshot.data() as RateDoc).count : 0;
    if (count >= rate.limit) {
      throw new AppError('RATE_LIMITED', { retryAfterSeconds: Math.max(1, Math.ceil((windowEnd - now) / 1000)) });
    }
    tx.set(ref, { count: count + 1, expiresAt: ts(windowEnd + 60_000) } satisfies RateDoc);
  });
}

function rateWindow(deps: Deps, scope: string, subject: string, rate: RateLimit, now: number) {
  const windowMs = rate.windowSeconds * 1000;
  const windowIndex = Math.floor(now / windowMs);
  const key = keyedHash(deps.pepper, 'rate', `${scope}|${subject}|${windowIndex}`).slice(0, 40);
  return { ref: refs(deps.db).rate(key), windowEnd: (windowIndex + 1) * windowMs };
}

/**
 * Whether the allowance of this subject is used up right now, without spending any (SEC-10: a lock that is counted
 * elsewhere, on failures). A plain read.
 */
export async function rateSpent(deps: Deps, scope: string, subject: string, rate: RateLimit): Promise<boolean> {
  const { ref } = rateWindow(deps, scope, subject, rate, deps.now());
  const snapshot = await ref.get();
  return snapshot.exists && (snapshot.data() as RateDoc).count >= rate.limit;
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
    const snapshots = await tx.getAll(...windows.map((window) => window.ref));
    const counts = snapshots.map((snapshot) => (snapshot.exists ? (snapshot.data() as RateDoc).count : 0));
    windows.forEach((window, index) => {
      if ((counts[index] ?? 0) >= window.rate.limit) {
        onRefused?.(window.scope);
        throw new AppError('RATE_LIMITED', { retryAfterSeconds: Math.max(1, Math.ceil((window.windowEnd - now) / 1000)) });
      }
    });
    windows.forEach((window, index) => {
      tx.set(window.ref, { count: (counts[index] ?? 0) + 1, expiresAt: ts(window.windowEnd + 60_000) } satisfies RateDoc);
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
