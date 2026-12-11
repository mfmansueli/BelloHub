// D280 (BB11, BB12): her page preview at /v/<token>. The booking screens it reuses lead only to the preview's own
// steps, and while it is on screen the page can call nothing but the two preview functions.

import { afterEach, describe, expect, it } from 'vitest';

import { createApi } from '../../src/api/client';
import { ApiError } from '../../src/api/errors';
import type { Transport } from '../../src/api/transport';
import { parseRoute, routePath, routeStore, slugRoute } from '../../src/app/router';

const TOKEN = 'Pv0123456789abcdefghij';

function recording(answer: unknown = {}): { transport: Transport; calls: { name: string; data: unknown }[] } {
  const calls: { name: string; data: unknown }[] = [];
  const transport: Transport = {
    call: (name: string, data: unknown) => {
      calls.push({ name, data });
      return Promise.resolve(answer);
    },
  };
  return { transport, calls };
}

const SLOTS = { timeZoneID: 'America/Sao_Paulo', durationMinutes: 60, paused: false, days: [] };

afterEach(() => {
  routeStore.set({ kind: 'landing' });
});

describe('the preview route', () => {
  it('reads /v/<token> and its three steps, and nothing else under /v', () => {
    expect(parseRoute(`/v/${TOKEN}`)).toEqual({ kind: 'preview', token: TOKEN, step: 'home' });
    expect(parseRoute(`/v/${TOKEN}/service`)).toEqual({ kind: 'preview', token: TOKEN, step: 'service' });
    expect(parseRoute(`/v/${TOKEN}/time`)).toEqual({ kind: 'preview', token: TOKEN, step: 'time' });
    expect(parseRoute(`/v/${TOKEN}/end`)).toEqual({ kind: 'preview', token: TOKEN, step: 'end' });
    for (const path of ['/v', '/v/short', `/v/${TOKEN}/you`, `/v/${TOKEN}/time/x`]) expect(parseRoute(path), path).toEqual({ kind: 'notFound' });
    expect(routePath({ kind: 'preview', token: TOKEN, step: 'time' })).toBe(`/v/${TOKEN}/time`);
  });

  it("keeps her booking flow's links inside the preview, and ends it where a client would type her details", () => {
    expect(slugRoute('maria', 'service')).toEqual({ kind: 'slug', slug: 'maria', step: 'service' });
    routeStore.set({ kind: 'preview', token: TOKEN, step: 'home' });
    expect(slugRoute('maria')).toEqual({ kind: 'preview', token: TOKEN, step: 'home' });
    expect(slugRoute('maria', 'service')).toEqual({ kind: 'preview', token: TOKEN, step: 'service' });
    expect(slugRoute('maria', 'time')).toEqual({ kind: 'preview', token: TOKEN, step: 'time' });
    for (const step of ['you', 'verify', 'firstVisit', 'review', 'booked'] as const) {
      expect(slugRoute('maria', step)).toEqual({ kind: 'preview', token: TOKEN, step: 'end' });
    }
    expect(slugRoute('maria', 'find')).toEqual({ kind: 'preview', token: TOKEN, step: 'home' });
  });
});

describe('the API during a preview', () => {
  it('asks for the draft times with the token, never the slug or a hold key', async () => {
    const { transport, calls } = recording(SLOTS);
    const api = createApi(transport, () => TOKEN);
    await api.getSlots({ slug: 'maria', serviceId: 's1', addOnIds: ['a1'], guests: 1, from: '2026-10-02', to: '2026-10-03', holdKey: 'k'.repeat(22) });
    expect(calls).toEqual([
      { name: 'getPreviewSlots', data: { token: TOKEN, serviceId: 's1', optionIds: undefined, addOnIds: ['a1'], guests: 1, from: '2026-10-02', to: '2026-10-03' } },
    ]);
  });

  it('refuses every other call without reaching the server', async () => {
    const { transport, calls } = recording();
    const api = createApi(transport, () => TOKEN);
    const tries: Promise<unknown>[] = [
      api.holdSlot({ slug: 'maria', serviceId: 's1', startsAt: '2026-10-02T13:00:00.000Z', holdKey: 'k'.repeat(22) }),
      api.getPublicPage('maria'),
      api.joinWaitlist({ slug: 'maria', serviceId: 's1', name: 'Ana', phone: '+5511987654321', locale: 'pt-BR', dayFrom: '2026-10-02', dayTo: '2026-10-03' }),
      api.checkBookingGate('maria', { token: 'd'.repeat(22) }),
      api.findBookings({ slug: 'maria', email: 'a@b.co', proof: 'p' } as never),
    ];
    for (const attempt of tries) await expect(attempt).rejects.toBeInstanceOf(ApiError);
    expect(calls).toEqual([]);
  });

  it('reads the draft page in the shape of her public page', async () => {
    const { transport, calls } = recording();
    const api = createApi(transport, () => TOKEN);
    await api.getPreviewPage(TOKEN).catch(() => undefined);
    expect(calls[0]).toEqual({ name: 'getPreviewPage', data: { token: TOKEN } });
  });

  it('calls the live functions as before when no preview is on screen', async () => {
    const { transport, calls } = recording(SLOTS);
    const api = createApi(transport, () => null);
    await api.getSlots({ slug: 'maria', serviceId: 's1', from: '2026-10-02', to: '2026-10-02' });
    expect(calls[0]?.name).toBe('getSlots');
  });
});
