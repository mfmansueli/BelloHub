// Shared fixtures of the end-to-end tests.
//
//   mock     the test controls of the mock API (seed a booking, read what the "server" holds)
//   slugFor  a professional of its own for this test, so parallel tests never share bookings
//   guard    runs around EVERY test and fails it when the page breaks a promise of docs/10 section 10:
//            a request to another origin, a cookie, a CSP violation, an uncaught error, or anything in browser
//            storage besides the chosen language and the non-clinical booking draft

import { test as base, expect, type APIRequestContext, type Page } from '@playwright/test';

export { expect };

export interface Options {
  /** Throttle the CPU four times and the network to slow 4G (Chromium only). */
  readonly lowEnd: boolean;
}

export interface SeedInput {
  readonly slug: string;
  readonly startsInMinutes: number;
  readonly status?: 'confirmed' | 'pendingApproval' | 'completed' | 'cancelledByClient' | 'cancelledByPro' | 'declined' | 'noShow';
  readonly serviceId?: string;
  readonly phone?: string;
  readonly email?: string;
  readonly name?: string;
  readonly rescheduleCount?: number;
  readonly intake?: 'pending' | 'done';
  readonly guests?: number;
  readonly checkIn?: boolean;
  readonly policy?: Record<string, unknown>;
  readonly declinedMoveMinutes?: number;
  /** D47: the no-show rule frozen on the booking (sent beside the policy, JOURNEY-15). */
  readonly noShow?: { readonly limit: number; readonly lateCancelCounts: boolean };
  /** D116: a home visit. */
  readonly atClientHome?: boolean;
}

export interface Seeded {
  readonly token: string;
  readonly bookingId: string;
  readonly portalToken: string;
}

export interface StoredBookingView {
  readonly id: string;
  readonly status: string;
  readonly serviceId: string;
  /** D183: the options booked; empty for a service without options. */
  readonly optionIds: string[];
  readonly addOnIds: string[];
  readonly guests: number;
  readonly startsAt: string;
  readonly durationMinutes: number;
  readonly client: { name: string; phone: string; email?: string; locale: string };
  readonly note: string | null;
  /** "Confirm on WhatsApp": `whatsapp` and the reference; null for a verified booking. */
  readonly verification: string | null;
  readonly reference: string | null;
  /** D116: the booking is a home visit. */
  readonly atClientHome: boolean;
  readonly rescheduleCount: number;
  readonly clientConfirmedAt: string | null;
  readonly lateByMinutes: number | null;
  readonly intake: string;
}

export interface InboxItem {
  readonly slug: string;
  readonly bookingId: string;
  /** FORMS-B: the form link the item came through (its `bookingId` is empty). */
  readonly formLinkId?: string;
  readonly kind: string;
  readonly itemId: string;
  readonly payload: Record<string, unknown>;
  readonly sizeBytes: number;
}

export class Mock {
  constructor(private readonly request: APIRequestContext) {}

  private async post<T>(path: string, body: unknown): Promise<T> {
    const response = await this.request.post(path, { data: body });
    expect(response.ok(), `${path} -> ${response.status()}`).toBe(true);
    return (await response.json()) as T;
  }

  private async get<T>(path: string): Promise<T> {
    const response = await this.request.get(path);
    expect(response.ok(), `${path} -> ${response.status()}`).toBe(true);
    return (await response.json()) as T;
  }

  seed(input: SeedInput): Promise<Seeded> {
    return this.post<Seeded>('/__test/seed', input);
  }

  /** WEB-18: the professional changes the booking while the page is open. */
  async setStatus(bookingId: string, status: 'cancelledByPro' | 'confirmed' | 'noShow'): Promise<void> {
    await this.post('/__test/set-status', { bookingId, status });
  }

  async seedPortal(slug: string, name = 'Ana', phone = '+5511912345678', mode: 'direct' | 'approval' | 'paused' = 'direct'): Promise<string> {
    return (await this.post<{ portalToken: string }>('/__test/seed-portal', { slug, name, phone, mode })).portalToken;
  }

  /** A waiting-list offer the professional sent (`/{slug}/time?offer=<holdKey>`, API.md 5.4). */
  seedOffer(slug: string, expired = false): Promise<{ holdKey: string; startsAt: string; serviceId: string }> {
    return this.post('/__test/seed-offer', { slug, expired });
  }

  /** A trusted device for `email` on `slug` (API.md 5.8 `device`), as an earlier code-verified booking leaves it. */
  seedDevice(slug: string, email: string, phone?: string): Promise<{ token: string; expiresAt: string }> {
    return this.post('/__test/seed-device', { slug, email, ...(phone === undefined ? {} : { phone }) });
  }

  /** The hold keys booking codes were sent with (API.md 5.5: the hold is stretched to the code's life). */
  async codeHolds(): Promise<string[]> {
    return (await this.get<{ items: string[] }>('/__test/code-holds')).items;
  }

  /** WEB-09: she replaces her inbox key; envelopes sealed to the old one are refused from now on. Returns the new key id. */
  async rotateKey(slug: string): Promise<string> {
    return (await this.post<{ keyId: string }>('/__test/rotate-key', { slug })).keyId;
  }

  /**
   * FORMS-B: a form link her app made for one client: her own form (`custom`), her form with a photo and a file request
   * (`requests`, D188), one of her consents (`consent`, with `selfie` when it asks for one), her form ending in a
   * signature step (`signed`, D223 W5) or her health form.
   */
  seedFormLink(
    slug: string,
    kind: 'custom' | 'health' | 'requests' | 'consent' | 'signed',
    state: { expired?: boolean; answered?: boolean; selfie?: boolean; visit?: boolean; document?: boolean } = {},
  ): Promise<{ token: string; linkId: string }> {
    return this.post('/__test/seed-form-link', { slug, kind, ...state });
  }

  /** The form link ends while the client has it open. */
  async endFormLink(token: string, how: 'cancelled' | 'expired'): Promise<void> {
    await this.post('/__test/end-form-link', { token, how });
  }

  /** D280: the preview token her app would open for her page (`expired`: one that already ended). */
  async seedPreview(slug: string, expired = false): Promise<string> {
    return (await this.post<{ token: string }>('/__test/seed-preview', { slug, expired })).token;
  }

  async seedExpired(slug: string): Promise<string> {
    return (await this.post<{ token: string }>('/__test/seed-expired', { slug })).token;
  }

  async bookings(slug: string): Promise<StoredBookingView[]> {
    return (await this.get<{ items: StoredBookingView[] }>(`/__test/bookings?slug=${slug}`)).items;
  }

  async inbox(slug: string): Promise<InboxItem[]> {
    return (await this.get<{ items: InboxItem[] }>(`/__test/inbox?slug=${slug}`)).items;
  }

  async waitlist(slug: string): Promise<Record<string, unknown>[]> {
    return (await this.get<{ items: Record<string, unknown>[] }>('/__test/waitlist')).items.filter((item) => item['slug'] === slug);
  }

  async rescheduleRequests(slug: string): Promise<Record<string, unknown>[]> {
    return (await this.get<{ items: Record<string, unknown>[] }>('/__test/requests')).items.filter((item) => item['slug'] === slug);
  }
}

export interface SeenRequest {
  readonly url: string;
  readonly method: string;
  readonly body: string | null;
}

export interface Guard {
  /** Every request the browser made during this test. */
  readonly requests: SeenRequest[];
  /** Skip the storage assertion for a test that checks storage itself. */
  allowStorage(keys: RegExp): void;
}

interface Fixtures {
  readonly mock: Mock;
  readonly slugFor: (scenario: string) => string;
  readonly guard: Guard;
}

interface CspViolation {
  readonly directive: string;
  readonly blockedURI: string;
  readonly sample: string;
  readonly source: string;
  /** How many `<select>` elements the page held when the violation fired. */
  readonly selects: number;
}

/**
 * WebKit (Playwright's build, iPhone profile and desktop alike) reports one `style-src-attr inline` violation with
 * an empty sample for every `<select>` element it creates: the style is in its own user-agent shadow tree, not in
 * the page (bisected with static pages under the same policy; the refused style changes nothing: computed style,
 * box and behaviour are identical with and without the policy; docs/agent-notes/web.md section 5). Only that exact
 * signature is tolerated, only on WebKit, only when the page holds a `<select>`; any other violation still fails.
 */
function isWebKitSelectQuirk(violation: CspViolation, browserName: string): boolean {
  return browserName === 'webkit' && violation.selects > 0 && violation.directive === 'style-src-attr' && violation.blockedURI === 'inline' && violation.sample === '';
}

/**
 * The style Playwright itself adds to the page to hide the caret when it takes the screenshot of a FAILED test
 * (`screenshot: 'only-on-failure'`): WebKit reports it as `style-src-elem inline` with no source file, from line 5 of
 * its injected sheet. It is the consequence of a failure, never its cause, so in a test that already failed it is
 * not reported again; that line used to be the visible error of the rare WebKit timeout on the code step and hid the
 * real one (w3-webcal.md:82, w4-web.md:87). In a passing test the same violation still fails the test.
 */
function isFailureScreenshotStyle(violation: CspViolation, failed: boolean): boolean {
  return failed && violation.directive === 'style-src-elem' && violation.blockedURI === 'inline' && violation.source.startsWith(':');
}

const SILENT_SCHEMES = /^(data|blob|about):/;

export const test = base.extend<Fixtures & Options>({
  lowEnd: [false, { option: true }],

  mock: async ({ request }, use) => {
    await use(new Mock(request));
  },

  // Playwright wants a destructuring pattern as the first argument, even when no fixture is used.
  // eslint-disable-next-line no-empty-pattern
  slugFor: async ({}, use, testInfo) => {
    // One short random tail per test: `maria-approval-tw2k7q4`. The mock reads "-t<id>" as "same professional,
    // private bookings".
    const tail = `t${testInfo.workerIndex}${Math.random().toString(36).slice(2, 6)}`;
    await use((scenario) => `${scenario}-${tail}`);
  },

  page: async ({ page, lowEnd, browserName }, use) => {
    if (lowEnd && browserName === 'chromium') {
      const session = await page.context().newCDPSession(page);
      await session.send('Emulation.setCPUThrottlingRate', { rate: 4 });
      await session.send('Network.enable');
      await session.send('Network.emulateNetworkConditions', {
        offline: false,
        latency: 150,
        downloadThroughput: (1.6 * 1024 * 1024) / 8,
        uploadThroughput: (750 * 1024) / 8,
      });
    }
    await use(page);
  },

  guard: [
    async ({ context, baseURL, browserName }, use, testInfo) => {
      const requests: SeenRequest[] = [];
      const problems: string[] = [];
      const violations: CspViolation[] = [];
      let quirks = 0;
      // The language, the booking draft (session) and a trusted-device token per page (API.md 5.8 `device`), and per page
      // "a photo was sent" / "her app has her photo" under a hash of the address (D177, lib/photoAsk.ts).
      const storageAllowed: RegExp[] = [/^bh\.lang$/, /^bh\.draft\./, /^bh\.device\./, /^bh\.photo(Sent|Known)\.[0-9a-f]{12}$/];
      const origin = new URL(baseURL ?? 'http://127.0.0.1:4010').origin;

      // Every violation of every page and navigation reaches the test at once (a page that navigated away keeps nothing).
      await context.exposeBinding('__cspReport', (_source, violation: CspViolation) => {
        if (isWebKitSelectQuirk(violation, browserName)) quirks += 1;
        else violations.push(violation);
      });
      await context.addInitScript(() => {
        document.addEventListener('securitypolicyviolation', (event) => {
          const report = (window as unknown as { __cspReport?: (violation: CspViolation) => void }).__cspReport;
          report?.({ directive: event.violatedDirective, blockedURI: event.blockedURI, sample: event.sample, source: `${event.sourceFile}:${event.lineNumber}`, selects: document.querySelectorAll('select').length });
        });
      });
      context.on('request', (request) => {
        requests.push({ url: request.url(), method: request.method(), body: request.postData() });
        if (!SILENT_SCHEMES.test(request.url()) && new URL(request.url()).origin !== origin) problems.push(`request left the allowed origins: ${request.url()}`);
      });
      const consoleReports: string[] = [];
      context.on('console', (message) => {
        if (message.type() === 'error' && /content security policy|refused to/i.test(message.text())) consoleReports.push(`CSP: ${message.text()}`);
      });
      context.on('weberror', (error) => {
        problems.push(`uncaught error in the page: ${error.error().message}`);
      });

      const guard: Guard = {
        requests,
        allowStorage: (keys) => {
          storageAllowed.push(keys);
        },
      };
      await use(guard);

      const failed = testInfo.status === 'failed' || testInfo.status === 'timedOut';
      let screenshotStyles = 0;
      for (const violation of violations) {
        if (isFailureScreenshotStyle(violation, failed)) screenshotStyles += 1;
        else problems.push(`CSP violation: ${violation.directive} ${violation.blockedURI} ${violation.sample} ${violation.source}`);
      }

      for (const page of context.pages()) {
        if (page.isClosed() || !page.url().startsWith('http')) continue;
        try {
          const state = await page.evaluate(() => ({
            local: Object.keys(window.localStorage),
            session: Object.keys(window.sessionStorage),
            cookie: document.cookie,
          }));
          for (const key of [...state.local, ...state.session]) {
            if (!storageAllowed.some((allowed) => allowed.test(key))) problems.push(`browser storage holds ${key}`);
          }
          if (state.cookie !== '') problems.push('document.cookie is not empty');
        } catch {
          // A page that is navigating or crashed has nothing left to inspect.
        }
      }
      // The console line that accompanies the quirk ("Refused to apply a stylesheet...") is excused once per quirk;
      // a real refused style keeps its console line as a problem.
      let excused = quirks + screenshotStyles;
      for (const report of consoleReports) {
        if (excused > 0 && /refused to apply a stylesheet/i.test(report)) excused -= 1;
        else problems.push(report);
      }
      const cookies = await context.cookies();
      if (cookies.length > 0) problems.push(`cookies were set: ${cookies.map((cookie) => cookie.name).join(', ')}`);
      expect(problems, 'promises of docs/10 section 10').toEqual([]);
    },
    { auto: true },
  ],
});

// MARK: Page helpers

/** Waits for the app to render its first screen. */
export async function ready(page: Page): Promise<void> {
  await expect(page.locator('main')).toBeVisible();
}

export async function open(page: Page, path: string): Promise<void> {
  await goto(page, path);
  await ready(page);
}

/**
 * WebKit on macOS sometimes refuses a navigation to the local mock with "The Internet connection appears to be offline"
 * (NSURLErrorNotConnectedToInternet): the system's reachability flickers for a moment during a full run, before any
 * request reaches the mock or the page. Only that error is tried again, while the browser keeps reporting it; anything
 * else (the mock down, a bad URL, a page error) fails at once. Each retry is noted on the test, so it never hides.
 */
const BROWSER_OFFLINE = /The Internet connection appears to be offline|net::ERR_INTERNET_DISCONNECTED|net::ERR_NETWORK_CHANGED/;

export async function goto(page: Page, path: string): Promise<void> {
  let failure: Error | undefined;
  await expect
    .poll(
      async () => {
        try {
          await page.goto(path);
          return 'loaded';
        } catch (error) {
          if (error instanceof Error && BROWSER_OFFLINE.test(error.message)) {
            test.info().annotations.push({ type: 'navigation retried', description: `${path}: ${error.message.split('\n')[0] ?? ''}` });
            return 'offline';
          }
          failure = error instanceof Error ? error : new Error(String(error));
          return 'failed';
        }
      },
      { message: `the browser kept reporting the network offline for ${path}`, intervals: [250, 500, 1_000] },
    )
    .not.toBe('offline');
  if (failure !== undefined) throw failure;
}

/** A checkbox or radio inside a styled label is visually replaced; the label is what a finger taps. */
export async function tap(page: Page, testId: string): Promise<void> {
  const target = page.getByTestId(testId);
  const tag = await target.evaluate((element) => element.tagName.toLowerCase() + ':' + (element as HTMLInputElement).type);
  if (tag === 'input:checkbox' || tag === 'input:radio') await page.locator('label', { has: target }).click();
  else await target.click();
}

export async function noHorizontalScroll(page: Page): Promise<void> {
  const overflow = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
  expect(overflow, 'horizontal overflow in px').toBeLessThanOrEqual(0);
}

/** The visible text of the main area, for assertions that must not depend on layout. */
export async function mainText(page: Page): Promise<string> {
  return (await page.locator('main').innerText()).replace(/\s+/g, ' ');
}

/**
 * Waits until Bk-4 has its free times: the calendar has drawn and is no longer busy (the page's own loaded state, set
 * when getSlots answers, whether the answer came from the service step's prefetch or from Bk-4's own request). A slow
 * answer is waited for; an answer that failed stops here with the page's error instead of a bare "no time found".
 */
export async function timesLoaded(page: Page): Promise<void> {
  const calendar = page.getByRole('grid');
  // A cold answer under a full run (three projects, four workers) can take longer than the 10 s default.
  await expect(calendar, 'the Bk-4 calendar').toBeVisible({ timeout: 30_000 });
  await expect(calendar, 'the free times of the month').not.toHaveAttribute('aria-busy', 'true', { timeout: 30_000 });
  const error = page.getByTestId('error');
  if (await error.isVisible()) throw new Error(`Bk-4 could not load the free times: ${(await error.innerText()).trim()}`);
}

/**
 * Shows a day with at least two free times. Late in the evening, today may have only one time left, so a test that
 * picks the second time moves to the next free day instead of failing at night.
 */
export async function showDayWithTwoTimes(page: Page): Promise<void> {
  const slots = page.locator('[data-testid^="slot-"]');
  await expect(slots.first()).toBeVisible();
  if ((await slots.count()) >= 2) return;
  const days = page.locator('[data-state="free"]');
  const total = await days.count();
  for (let index = 0; index < total; index += 1) {
    await days.nth(index).click();
    await expect(slots.first()).toBeVisible();
    if ((await slots.count()) >= 2) return;
  }
  throw new Error('no day in view has two free times');
}
