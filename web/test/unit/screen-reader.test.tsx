// @vitest-environment jsdom
// The booking flow as a screen reader says it (accessibility-excellence.md §2.7: axe cannot judge what is announced or
// in what order). Guidepup's virtual screen reader follows focus and live regions in jsdom like VoiceOver and NVDA do;
// the real page talks to the in-process mock API. It checks that every step announces its heading, that a field left
// empty is announced as an error, that the chosen time is said as pressed, and that the confirmation is spoken. A
// nightly run with the real VoiceOver on macOS is the optional next step (§5, after launch).
import { readFileSync } from 'node:fs';

import { virtual } from '@guidepup/virtual-screen-reader';
import { render } from 'preact';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';

import en from '../../src/i18n/en.json';
import { startMock, type MockServer } from '../mock-server/server';

const SLUG = 'maria-tsr1';
const CODE = '654321';

let mock: MockServer;
const realFetch = globalThis.fetch;

/** The catalog's English, with its placeholders filled, so the test follows the copy instead of repeating it. */
function english(key: keyof typeof en, values: Record<string, string> = {}): string {
  const message = en[key];
  if (typeof message !== 'string') throw new Error(`${key} is a plural`);
  return message.replace(/\{(\w+)\}/g, (_match, name: string) => values[name] ?? '');
}

async function until(check: () => boolean, what: string, ms = 10_000): Promise<void> {
  const end = Date.now() + ms;
  while (!check()) {
    if (Date.now() > end) throw new Error(`timed out waiting for ${what}`);
    await new Promise((resolve) => setTimeout(resolve, 20));
  }
}

const byTestId = (id: string): HTMLElement | null => document.querySelector<HTMLElement>(`[data-testid="${id}"]`);

async function click(id: string): Promise<void> {
  await until(() => byTestId(id) !== null, id);
  byTestId(id)?.click();
}

async function type(id: string, value: string): Promise<void> {
  await until(() => byTestId(id) !== null, id);
  const input = byTestId(id) as HTMLInputElement;
  input.focus();
  input.value = value;
  input.dispatchEvent(new Event('input', { bubbles: true }));
}

/** Waits until the screen reader has said `phrase` (or a phrase that contains it). */
async function heard(phrase: string): Promise<number> {
  let at = -1;
  const end = Date.now() + 10_000;
  while (at < 0) {
    const log = await virtual.spokenPhraseLog();
    at = log.findIndex((spoken) => spoken.includes(phrase));
    if (at >= 0) return at;
    if (Date.now() > end) throw new Error(`never heard "${phrase}"; heard:\n${log.join('\n')}`);
    await new Promise((resolve) => setTimeout(resolve, 20));
  }
  return at;
}

beforeAll(async () => {
  mock = await startMock(0, null);
  const { port } = mock.server.address() as { port: number };
  globalThis.fetch = (input: RequestInfo | URL, init?: RequestInit): Promise<Response> => {
    const path = String(input);
    // The mock serves no built site here, so the telephone data comes from the folder the site is built from.
    if (path.startsWith('/phone/')) return Promise.resolve(new Response(readFileSync(`${process.cwd()}/public${path}`), { headers: { 'Content-Type': 'application/json' } }));
    return realFetch(new URL(path, `http://127.0.0.1:${port}`), init);
  };
  // jsdom has no scrolling; the page only asks for it to bring things into view.
  window.scrollTo = (): void => undefined;
  window.history.replaceState(null, '', `/${SLUG}`);
  // The router reads the address when it loads, so the app is imported after the address is set.
  const { App } = await import('../../src/app/App');
  const { startRouter } = await import('../../src/app/router');
  const { setLanguage } = await import('../../src/i18n');
  await setLanguage('en');
  const root = document.createElement('div');
  root.id = 'app';
  document.body.append(root);
  render(<App />, root);
  startRouter();
  await virtual.start({ container: document.body });
});

afterAll(async () => {
  await virtual.stop();
  globalThis.fetch = realFetch;
  await mock.close();
});

describe('the booking flow with a screen reader', () => {
  it('says each step, the time chosen, the errors and the confirmation, in that order', async () => {
    // Bk-1: choosing a service on her page opens Bk-2 with it chosen.
    await click('service-brazilian');
    const service = await heard(`heading, ${english('bk2.title')}, level 1`);
    await click('continue');

    const time = await heard(`heading, ${english('bk4.title')}, level 1`);
    await until(() => document.querySelector('[data-testid^="slot-"]') !== null, 'a free time');
    const slot = document.querySelector<HTMLElement>('[data-testid^="slot-"]:not([aria-disabled="true"])');
    if (slot === null) throw new Error('no free time');
    slot.focus();
    slot.click();
    const pressed = await heard(`button, ${slot.textContent?.trim() ?? ''}, pressed`);
    // The list of times is not read out as one run-together announcement when it loads.
    expect((await virtual.spokenPhraseLog()).some((spoken) => /^polite: .*\d{2}:\d{2}\d{2}:\d{2}/.test(spoken))).toBe(false);
    await click('continue');

    const details = await heard(`heading, ${english('bk5.title')}, level 1`);
    await click('send-code');
    const error = await heard(english('bk5.err.name'));
    await type('name', 'Helena Duarte');
    await type('phone', '11 91234 5678');
    if (byTestId('confirm-phone') !== null) await type('confirm-phone', '11 91234 5678');
    await type('email', 'helena@example.com');
    if (byTestId('confirm-email') !== null) await type('confirm-email', 'helena@example.com');
    await click('send-code');

    const code = await heard(`heading, ${english('bk6.title')}, level 1`);
    await type('code', CODE);
    await until(() => byTestId('verify')?.getAttribute('aria-disabled') !== 'true' && !(byTestId('verify') as HTMLButtonElement | null)?.disabled, 'Verify enabled');
    await click('verify');

    const firstVisit = await heard(`heading, ${english('bk7.title', { name: 'Maria' })}, level 1`);
    await click('confirm');
    const booked = await heard(`heading, ${english('bk8.title')}, level 1`);

    expect([service, time, pressed, details, error, code, firstVisit, booked]).toEqual([...[service, time, pressed, details, error, code, firstVisit, booked]].sort((a, b) => a - b));
  });
});
