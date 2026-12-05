// lib/pageLeave: a request that starts while the page is being left waits, and goes out when the page stays after all.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import { createTransport } from '../../src/api/transport';
import { createPageLeave } from '../../src/lib/pageLeave';

describe('createPageLeave', () => {
  beforeEach(() => {
    vi.useFakeTimers();
  });
  afterEach(() => {
    vi.useRealTimers();
  });

  function setUp(): { page: EventTarget; sent: string[]; call: () => Promise<unknown> } {
    const page = new EventTarget();
    const sent: string[] = [];
    const fetchImpl = ((url: string) => {
      sent.push(url);
      return Promise.resolve(new Response(JSON.stringify({ result: { ok: true } })));
    }) as typeof fetch;
    const transport = createTransport({ baseUrl: '/api', fetchImpl, leave: createPageLeave(page, 3_000) });
    return { page, sent, call: () => transport.call('getBooking', {}) };
  }

  it('a page nobody leaves asks in the same task', () => {
    const { sent, call } = setUp();
    void call();
    expect(sent).toEqual(['/api/getBooking']);
  });

  it('a page being left sends nothing, and asks once when it stays after all', async () => {
    const { page, sent, call } = setUp();
    page.dispatchEvent(new Event('beforeunload'));
    const answer = call();
    await vi.advanceTimersByTimeAsync(2_999);
    expect(sent).toEqual([]);
    await vi.advanceTimersByTimeAsync(1);
    await expect(answer).resolves.toEqual({ ok: true });
    expect(sent).toEqual(['/api/getBooking']);
  });

  it('a second try to leave during the wait starts it again', async () => {
    const { page, sent, call } = setUp();
    page.dispatchEvent(new Event('beforeunload'));
    void call();
    await vi.advanceTimersByTimeAsync(2_000);
    page.dispatchEvent(new Event('beforeunload'));
    await vi.advanceTimersByTimeAsync(2_999);
    expect(sent).toEqual([]);
    await vi.advanceTimersByTimeAsync(1);
    expect(sent).toHaveLength(1);
  });

  it('a page back from the history cache asks at once', () => {
    const { page, sent, call } = setUp();
    page.dispatchEvent(new Event('beforeunload'));
    page.dispatchEvent(new Event('pageshow'));
    void call();
    expect(sent).toHaveLength(1);
  });

  it('without a page (a script) it never waits', () => {
    expect(createPageLeave(undefined)()).toBeNull();
  });
});
