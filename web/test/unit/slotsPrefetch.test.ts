import { describe, expect, it, vi } from 'vitest';

import type { SlotQuery, SlotsResponse } from '../../src/api/types';
import {
  createSlotsCache,
  initialView,
  prefetchChoice,
  prefetchSlots,
  slotsKey,
  slotsQuery,
  slotsRange,
  type SlotsChoice,
} from '../../src/app/booking/slotsPrefetch';

// The Bk-4 prefetch (owner report 2026-11-25): the service step asks for the month's free times early, Bk-4 takes
// the answer once, within a minute, for exactly the same question; anything else asks the server as before.

const ZONE = 'America/Sao_Paulo';
// 2026-11-25 15:00 in São Paulo.
const NOW = Date.parse('2026-11-25T18:00:00Z');
const CHOICE: SlotsChoice = { serviceId: 'glow', addOnIds: ['brow'], guests: 1 };

function makeQuery(overrides: Partial<SlotQuery> = {}): SlotQuery {
  return { ...slotsQuery('maria', CHOICE, { from: '2026-11-25', to: '2026-11-30' }, 'hold-key-0123456789'), ...overrides };
}

function makeAnswer(slot = '2026-11-26T12:00:00.000Z'): SlotsResponse {
  return { timeZoneID: ZONE, durationMinutes: 75, paused: false, slots: [slot], more: [] };
}

/** A fetch whose answers the test settles by hand, counting the calls. */
function makeFetch(): { fetch: (query: SlotQuery) => Promise<SlotsResponse>; calls: SlotQuery[]; settle: (index: number, answer: SlotsResponse | Error) => void } {
  const calls: SlotQuery[] = [];
  const settlers: ((answer: SlotsResponse | Error) => void)[] = [];
  return {
    calls,
    fetch: (query) => {
      calls.push(query);
      return new Promise<SlotsResponse>((resolve, reject) => {
        settlers.push((answer) => {
          if (answer instanceof Error) reject(answer);
          else resolve(answer);
        });
      });
    },
    settle: (index, answer) => {
      settlers[index]?.(answer);
    },
  };
}

describe('slotsCache', () => {
  it('hands Bk-4 the prefetched answer without a second request', async () => {
    const server = makeFetch();
    const cache = createSlotsCache(server.fetch, { now: () => NOW });
    const key = slotsKey(CHOICE, { year: 2026, month: 11 });
    cache.prefetch(key, makeQuery());
    const loading = cache.load(key, makeQuery());
    server.settle(0, makeAnswer());
    await expect(loading).resolves.toEqual(makeAnswer());
    expect(server.calls).toHaveLength(1);
  });

  it('starts one request for the same question asked twice while it is fresh', () => {
    const server = makeFetch();
    const cache = createSlotsCache(server.fetch, { now: () => NOW });
    const key = slotsKey(CHOICE, { year: 2026, month: 11 });
    cache.prefetch(key, makeQuery());
    cache.prefetch(key, makeQuery());
    expect(server.calls).toHaveLength(1);
  });

  it('uses an answer once: the next load asks the server again', async () => {
    const server = makeFetch();
    const cache = createSlotsCache(server.fetch, { now: () => NOW });
    const key = slotsKey(CHOICE, { year: 2026, month: 11 });
    cache.prefetch(key, makeQuery());
    server.settle(0, makeAnswer());
    await cache.load(key, makeQuery());
    const again = cache.load(key, makeQuery());
    expect(server.calls).toHaveLength(2);
    server.settle(1, makeAnswer('2026-11-27T12:00:00.000Z'));
    await expect(again).resolves.toEqual(makeAnswer('2026-11-27T12:00:00.000Z'));
  });

  it('forgets an answer older than a minute', () => {
    const server = makeFetch();
    let now = NOW;
    const cache = createSlotsCache(server.fetch, { now: () => now });
    const key = slotsKey(CHOICE, { year: 2026, month: 11 });
    cache.prefetch(key, makeQuery());
    now += 60_001;
    void cache.load(key, makeQuery());
    expect(server.calls).toHaveLength(2);
  });

  it('keeps an answer for up to a minute', () => {
    const server = makeFetch();
    let now = NOW;
    const cache = createSlotsCache(server.fetch, { now: () => now });
    const key = slotsKey(CHOICE, { year: 2026, month: 11 });
    cache.prefetch(key, makeQuery());
    now += 60_000;
    void cache.load(key, makeQuery());
    expect(server.calls).toHaveLength(1);
  });

  it('never answers other add-ons, guests or month with the prefetched times', () => {
    const server = makeFetch();
    const cache = createSlotsCache(server.fetch, { now: () => NOW });
    cache.prefetch(slotsKey(CHOICE, { year: 2026, month: 11 }), makeQuery());
    void cache.load(slotsKey({ ...CHOICE, addOnIds: [] }, { year: 2026, month: 11 }), makeQuery({ addOnIds: [] }));
    void cache.load(slotsKey({ ...CHOICE, guests: 2 }, { year: 2026, month: 11 }), makeQuery({ guests: 2 }));
    void cache.load(slotsKey(CHOICE, { year: 2026, month: 12 }), makeQuery({ from: '2026-12-01', to: '2026-12-31' }));
    expect(server.calls).toHaveLength(4);
  });

  it('never answers another day range or hold key under the same key (a prefetch from before midnight)', () => {
    const server = makeFetch();
    const cache = createSlotsCache(server.fetch, { now: () => NOW });
    const key = slotsKey(CHOICE, { year: 2026, month: 11 });
    cache.prefetch(key, makeQuery());
    void cache.load(key, makeQuery({ from: '2026-11-26' }));
    cache.prefetch(key, makeQuery());
    void cache.load(key, makeQuery({ holdKey: 'another-hold-key-0123' }));
    expect(server.calls).toHaveLength(4);
  });

  it('a failed prefetch is silent: Bk-4 asks again and shows that answer', async () => {
    const server = makeFetch();
    const cache = createSlotsCache(server.fetch, { now: () => NOW });
    const key = slotsKey(CHOICE, { year: 2026, month: 11 });
    cache.prefetch(key, makeQuery());
    const loading = cache.load(key, makeQuery());
    server.settle(0, new Error('cold start timed out'));
    await vi.waitFor(() => {
      expect(server.calls).toHaveLength(2);
    });
    server.settle(1, makeAnswer());
    await expect(loading).resolves.toEqual(makeAnswer());
  });

  it('a prefetch that failed before Bk-4 opened leaves nothing behind', async () => {
    const server = makeFetch();
    const cache = createSlotsCache(server.fetch, { now: () => NOW });
    const key = slotsKey(CHOICE, { year: 2026, month: 11 });
    cache.prefetch(key, makeQuery());
    server.settle(0, new Error('offline'));
    await Promise.resolve();
    await Promise.resolve();
    void cache.load(key, makeQuery());
    expect(server.calls).toHaveLength(2);
  });

  it('a fetch that throws at once does not escape the prefetch', () => {
    const cache = createSlotsCache(() => {
      throw new Error('no network');
    }, { now: () => NOW });
    expect(() => {
      cache.prefetch('k', makeQuery());
    }).not.toThrow();
  });

  it('keeps only the latest few answers', () => {
    const server = makeFetch();
    const cache = createSlotsCache(server.fetch, { now: () => NOW, maxEntries: 2 });
    cache.prefetch('a', makeQuery({ guests: 0 }));
    cache.prefetch('b', makeQuery({ guests: 1 }));
    cache.prefetch('c', makeQuery({ guests: 2 }));
    void cache.load('a', makeQuery({ guests: 0 }));
    void cache.load('c', makeQuery({ guests: 2 }));
    expect(server.calls).toHaveLength(4);
  });
});

describe('slotsKey, slotsRange and initialView', () => {
  it('spells the choice and the month like Bk-4 always has', () => {
    expect(slotsKey(CHOICE, { year: 2026, month: 11 })).toBe('glow|brow|1|2026-11');
    expect(slotsKey({ serviceId: 'deep', addOnIds: [], guests: 0 }, { year: 2027, month: 1 })).toBe('deep||0|2027-1');
  });

  it('asks from today to the end of the month, in the business zone', () => {
    expect(slotsRange({ year: 2026, month: 11 }, ZONE, 60, NOW)).toEqual({ from: '2026-11-25', to: '2026-11-30' });
    expect(slotsRange({ year: 2026, month: 12 }, ZONE, 60, NOW)).toEqual({ from: '2026-12-01', to: '2026-12-31' });
  });

  it('stops at the booking horizon, and has nothing past it', () => {
    expect(slotsRange({ year: 2026, month: 12 }, ZONE, 10, NOW)).toEqual({ from: '2026-12-01', to: '2026-12-05' });
    expect(slotsRange({ year: 2027, month: 1 }, ZONE, 10, NOW)).toBeNull();
  });

  it('opens on the month of a time already chosen, else on the current one', () => {
    expect(initialView(null, ZONE, NOW)).toEqual({ year: 2026, month: 11 });
    expect(initialView('2026-12-03T13:00:00.000Z', ZONE, NOW)).toEqual({ year: 2026, month: 12 });
    // 23:30 on 30 November in São Paulo is already December in UTC: the business zone decides.
    expect(initialView(null, ZONE, Date.parse('2026-12-01T02:30:00Z'))).toEqual({ year: 2026, month: 11 });
  });
});

describe('prefetchChoice', () => {
  const service = (id: string): { id: string } => ({ id });
  const open = { acceptingBookings: true };
  const draft = { serviceId: null, addOnIds: [], guests: 0 };

  it('asks for the service in the draft, with its add-ons and guests', () => {
    const profile = { services: [service('glow'), service('deep')], booking: open } as never;
    expect(prefetchChoice(profile, { serviceId: 'deep', addOnIds: ['led'], guests: 2 })).toEqual({ serviceId: 'deep', addOnIds: ['led'], guests: 2 });
  });

  it('asks for the only service of a page that has one', () => {
    const profile = { services: [service('glow')], booking: open } as never;
    expect(prefetchChoice(profile, { ...draft, guests: 1 })).toEqual({ serviceId: 'glow', addOnIds: [], guests: 1 });
  });

  it('does not guess among several services, a service that is gone, or a paused page', () => {
    expect(prefetchChoice({ services: [service('glow'), service('deep')], booking: open } as never, draft)).toBeNull();
    expect(prefetchChoice({ services: [service('glow'), service('deep')], booking: open } as never, { ...draft, serviceId: 'old' })).toBeNull();
    expect(prefetchChoice({ services: [service('glow')], booking: { acceptingBookings: false } } as never, draft)).toBeNull();
  });
});

describe('prefetchSlots', () => {
  it('asks the question Bk-4 will ask first, under its key', () => {
    const server = makeFetch();
    const cache = createSlotsCache(server.fetch, { now: () => NOW });
    const profile = { slug: 'maria', timeZoneID: ZONE, booking: { maxDaysAhead: 60 } } as never;
    prefetchSlots(profile, CHOICE, { startsAt: null, holdKey: 'hold-key-0123456789' }, NOW, cache);
    expect(server.calls).toEqual([makeQuery()]);
    void cache.load('glow|brow|1|2026-11', makeQuery());
    expect(server.calls).toHaveLength(1);
  });

  it('asks nothing when the month has no bookable day left', () => {
    const server = makeFetch();
    const cache = createSlotsCache(server.fetch, { now: () => NOW });
    const profile = { slug: 'maria', timeZoneID: ZONE, booking: { maxDaysAhead: 0 } } as never;
    prefetchSlots(profile, CHOICE, { startsAt: '2027-03-03T13:00:00.000Z', holdKey: 'hold-key-0123456789' }, NOW, cache);
    expect(server.calls).toHaveLength(0);
  });
});
