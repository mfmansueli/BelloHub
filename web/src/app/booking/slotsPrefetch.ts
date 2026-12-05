// Bk-4's free times, asked for before Bk-4 opens. Owner report 2026-11-25: on a real iPhone the month waited for a
// cold getSlots (2.6 s on dev, 0.2 s warm), so the service step starts the request for the month Bk-4 will open on as
// soon as a service is chosen (or as soon as a page with one service opens), and Bk-4 picks the answer up instead of
// asking again. Always-on instances (minInstances) would fix the cold start too, but they are paid every hour of the
// day; this costs one request she was going to make anyway.
//
// In memory only, never in storage. One minute at most and one use per answer: free times change as other people
// book, and the hold checks the time again when she picks it, so a slightly old answer can never book a taken time.
// A failed prefetch is silent: Bk-4 then asks as it always did.

import { api } from '../../api/client';
import type { PublicProfile, SlotQuery, SlotsResponse } from '../../api/types';
import { hasOptions, optionsReady, selectedOptions } from './serviceOptions';
import { addDays, compareDateKeys, instantFromZoned, monthBounds, zonedDateKey, zonedParts, type DateKey } from '../../lib/datetime';

/** What the free times depend on besides the month: the service, its options (D183), its add-ons and the guests. */
export interface SlotsChoice {
  readonly serviceId: string;
  /** Absent or empty for a service without options. */
  readonly optionIds?: readonly string[];
  readonly addOnIds: readonly string[];
  readonly guests: number;
}

export interface MonthView {
  readonly year: number;
  readonly month: number;
}

const TTL_MS = 60_000;
const MAX_ENTRIES = 4;

/** Bk-4's request key without its retry counter: the same choice and month ask the server the same question. */
export function slotsKey(choice: SlotsChoice, view: MonthView): string {
  return `${choice.serviceId}${(choice.optionIds ?? []).length === 0 ? '' : `+${(choice.optionIds ?? []).join(',')}`}|${choice.addOnIds.join(',')}|${choice.guests}|${view.year}-${view.month}`;
}

/** The month Bk-4 opens on: the one of the time she already chose, else the current one, in the business zone. */
export function initialView(startsAt: string | null, timeZone: string, now: number): MonthView {
  const start: DateKey = startsAt === null ? zonedDateKey(now, timeZone) : zonedDateKey(Date.parse(startsAt), timeZone);
  const parts = zonedParts(Date.parse(`${start}T12:00:00Z`), 'UTC');
  return { year: parts.year, month: parts.month };
}

/**
 * The days of `view` Bk-4 asks for, as calendar days in the business zone: from today (or the 1st) to the end of the
 * month or the booking horizon, whichever comes first (at most 42 days, API.md 5.2). Null when none is left.
 */
export function slotsRange(view: MonthView, timeZone: string, maxDaysAhead: number, now: number): { from: DateKey; to: DateKey } | null {
  const horizonEnd = addDays(zonedDateKey(now, timeZone), maxDaysAhead);
  const bounds = monthBounds(view.year, view.month, timeZone);
  const from = zonedDateKey(Math.max(bounds.start, now), timeZone);
  const to = zonedDateKey(Math.min(bounds.end - 1, instantFromZoned(horizonEnd, 12, 0, timeZone)), timeZone);
  return compareDateKeys(from, to) > 0 ? null : { from, to };
}

/** The one getSlots query of a booking-page month, so the prefetch and Bk-4 can only ever ask the same thing. */
export function slotsQuery(slug: string, choice: SlotsChoice, range: { from: DateKey; to: DateKey }, holdKey: string): SlotQuery {
  return {
    slug,
    serviceId: choice.serviceId,
    // Sent only when chosen: a service without options is asked about exactly as before.
    ...(choice.optionIds === undefined || choice.optionIds.length === 0 ? {} : { optionIds: [...choice.optionIds] }),
    addOnIds: [...choice.addOnIds],
    guests: choice.guests,
    from: range.from,
    to: range.to,
    holdKey,
  };
}

/**
 * What to ask for before Bk-4: the service in the draft (with its add-ons and guests), else the only service of a page
 * that has one. Null when there is nothing to guess, or when the page takes no bookings.
 */
export function prefetchChoice(
  profile: Pick<PublicProfile, 'services' | 'booking'>,
  draft: {
    readonly serviceId: string | null;
    readonly optionIds?: readonly string[];
    readonly addOnIds: readonly string[];
    readonly guests: number;
  },
): SlotsChoice | null {
  if (!profile.booking.acceptingBookings) return null;
  const service = profile.services.find((candidate) => candidate.id === draft.serviceId);
  if (service !== undefined) {
    // A service with options has no length until an option is picked (D183): nothing to ask yet.
    if (!optionsReady(service, draft.optionIds ?? [])) return null;
    const optionIds = selectedOptions(service, draft.optionIds ?? []).map((option) => option.id);
    return { serviceId: service.id, ...(optionIds.length === 0 ? {} : { optionIds }), addOnIds: draft.addOnIds, guests: draft.guests };
  }
  const only = profile.services.length === 1 ? profile.services[0] : undefined;
  return only === undefined || hasOptions(only) ? null : { serviceId: only.id, addOnIds: [], guests: draft.guests };
}

export interface SlotsCache {
  /** Starts the request for `key` unless the same one is already fresh in the cache. Never throws, never rejects. */
  prefetch(key: string, query: SlotQuery): void;
  /** The prefetched answer for exactly this key and query (used once), else a new request; a failed prefetch asks again. */
  load(key: string, query: SlotQuery): Promise<SlotsResponse>;
  clear(): void;
}

interface Entry {
  readonly query: string;
  readonly at: number;
  readonly answer: Promise<SlotsResponse>;
}

export function createSlotsCache(
  fetchSlots: (query: SlotQuery) => Promise<SlotsResponse>,
  options: { readonly now?: () => number; readonly ttlMs?: number; readonly maxEntries?: number } = {},
): SlotsCache {
  const now = options.now ?? Date.now;
  const ttl = options.ttlMs ?? TTL_MS;
  const max = options.maxEntries ?? MAX_ENTRIES;
  const entries = new Map<string, Entry>();

  // The key names the choice and the month; the query also carries the day range and the hold key. Both must match,
  // so a prefetch from before midnight or from another hold is never shown as today's answer.
  const fresh = (key: string, query: string): Entry | undefined => {
    const entry = entries.get(key);
    if (entry === undefined) return undefined;
    if (entry.query !== query || now() - entry.at > ttl) {
      entries.delete(key);
      return undefined;
    }
    return entry;
  };

  return {
    prefetch(key, query) {
      const text = JSON.stringify(query);
      if (fresh(key, text) !== undefined) return;
      let answer: Promise<SlotsResponse>;
      try {
        answer = fetchSlots(query);
      } catch (error) {
        answer = Promise.reject(error instanceof Error ? error : new Error(String(error)));
      }
      const entry: Entry = { query: text, at: now(), answer };
      // A failure leaves nothing behind (and is never an unhandled rejection): Bk-4 will ask again.
      answer.catch(() => {
        if (entries.get(key) === entry) entries.delete(key);
      });
      entries.delete(key);
      entries.set(key, entry);
      while (entries.size > max) {
        const oldest = entries.keys().next().value;
        if (oldest === undefined) break;
        entries.delete(oldest);
      }
    },
    load(key, query) {
      const entry = fresh(key, JSON.stringify(query));
      if (entry === undefined) return fetchSlots(query);
      entries.delete(key);
      return entry.answer.catch(() => fetchSlots(query));
    },
    clear() {
      entries.clear();
    },
  };
}

/** The page's one cache, in front of the real API. */
export const slotsCache: SlotsCache = createSlotsCache((query) => api.getSlots(query));

/** Starts the request Bk-4 will make first for `choice`, on the month it will open on. */
export function prefetchSlots(
  profile: Pick<PublicProfile, 'slug' | 'timeZoneID' | 'booking'>,
  choice: SlotsChoice,
  draft: { readonly startsAt: string | null; readonly holdKey: string },
  now: number = Date.now(),
  cache: SlotsCache = slotsCache,
): void {
  const view = initialView(draft.startsAt, profile.timeZoneID, now);
  const range = slotsRange(view, profile.timeZoneID, profile.booking.maxDaysAhead, now);
  if (range === null) return;
  cache.prefetch(slotsKey(choice, view), slotsQuery(profile.slug, choice, range, draft.holdKey));
}
