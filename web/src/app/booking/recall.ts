// WEB-16: Bk-8 ("You're booked") and Bk-10 ("{name} will confirm this one") live on the answer of createBooking, which
// the page held only in memory, so a reload or Back-then-Forward sent the client to Bk-1 with no trace of her booking.
// The answer is now kept in the state of that one history entry (`history.state`): it lives exactly as long as the
// entry, is never written to Web Storage (docs/10 section 10), and holds what the page shows (the result with its
// personal link, the service, the time and her first name), never her phone or e-mail. The personal link is no more
// exposed there than in the history entry of a visited /m/{token} page.

import { useEffect } from 'preact/hooks';

import type { BookingEvent, BookingState, RecalledResult } from './machine';

const KEY = 'bhBooking';

interface Entry extends RecalledResult {
  readonly slug: string;
}

/** Keeps the answer on the current history entry (the /booked or /review page just opened). */
export function keepResult(slug: string, recalled: RecalledResult): void {
  if (typeof window === 'undefined') return;
  const entry: Entry = { slug, ...recalled };
  try {
    window.history.replaceState({ [KEY]: entry }, '', window.location.pathname);
  } catch {
    // A browser that refuses the state keeps the old behavior: a reload starts over.
  }
}

/** The answer kept on the current history entry for this page, if any. */
export function recalledResult(slug: string): RecalledResult | null {
  if (typeof window === 'undefined') return null;
  return readEntry((window.history.state as unknown) ?? null, slug);
}

/** Pure, for tests: the entry for `slug` in a history state, checked field by field. */
export function readEntry(state: unknown, slug: string): RecalledResult | null {
  if (typeof state !== 'object' || state === null) return null;
  const entry = (state as Record<string, unknown>)[KEY];
  if (typeof entry !== 'object' || entry === null) return null;
  const value = entry as Record<string, unknown>;
  const result = value['result'];
  if (value['slug'] !== slug || typeof result !== 'object' || result === null) return null;
  const status = (result as Record<string, unknown>)['status'];
  if (status !== 'confirmed' && status !== 'pendingApproval' && status !== 'paused') return null;
  const optionIds = Array.isArray(value['optionIds']) ? value['optionIds'].filter((id): id is string => typeof id === 'string') : [];
  const addOnIds = Array.isArray(value['addOnIds']) ? value['addOnIds'].filter((id): id is string => typeof id === 'string') : [];
  return {
    result: result as RecalledResult['result'],
    serviceId: typeof value['serviceId'] === 'string' ? value['serviceId'] : null,
    ...(optionIds.length === 0 ? {} : { optionIds }),
    addOnIds,
    guests: typeof value['guests'] === 'number' ? value['guests'] : 0,
    startsAt: typeof value['startsAt'] === 'string' ? value['startsAt'] : null,
    firstName: typeof value['firstName'] === 'string' ? value['firstName'] : '',
  };
}

/**
 * For Bk-8 and Bk-10: when the page opens with no answer in memory (a reload, Back then Forward) but the history entry
 * keeps one, it is restored. True while that is happening, so the screen waits instead of sending her to Bk-1.
 */
export function useRecall(slug: string, state: BookingState, dispatch: (event: BookingEvent) => void): boolean {
  const recalled = state.result === null ? recalledResult(slug) : null;
  useEffect(() => {
    if (recalled !== null) dispatch({ type: 'recall', recalled });
  }, [recalled, dispatch]);
  return recalled !== null;
}
