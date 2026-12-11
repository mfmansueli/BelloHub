// FORMS-B, a form link (`/f/{token}`): her own form, one question per step (Cl-10), her health form with no visit
// behind it, and the ends of a link (sent, already answered, cancelled, expired). As on every sealed page, what leaves
// the browser is the envelope only; the stand-in phone (the mock) opens it so a test can compare it with what was
// typed. The page has no points or results to show, and the sealed answers carry none.

import AxeBuilder from '@axe-core/playwright';
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import type { Page, Route } from '@playwright/test';

import { CUSTOM_FORM } from '../mock-server/fixtures';
import { expect, noHorizontalScroll, open, tap, test, type Guard, type InboxItem, type Mock } from './support';

const SECRET = 'SECRET-ANSWER-5c2e81';
const YES_ID = 'F0F00000-0000-4000-8000-000000000001';
type Question = (typeof CUSTOM_FORM.questions)[number];
/** The questions she answers, one per step: her form without its headings. */
const STEPS = CUSTOM_FORM.questions.filter((item) => item.kind !== 'section');
function question(index: number): Question {
  const found = STEPS[index];
  if (found === undefined) throw new Error('CUSTOM_FORM lost a question');
  return found;
}
const [SINGLE, MULTIPLE, YES_NO, NUMBER, TEXT] = [0, 1, 2, 3, 4].map(question) as [Question, Question, Question, Question, Question];
const optionId = (of: Question, index: number): string => of.options[index]?.id ?? '';

type Catalog = Record<string, string | Record<string, string>>;
function catalog(locale: string): Catalog {
  return JSON.parse(readFileSync(resolve(import.meta.dirname, `../../src/i18n/${locale}.json`), 'utf8')) as Catalog;
}

interface Envelope {
  v: number;
  suite: string;
  keyId: string;
  kind: string;
  itemId: string;
  enc: string;
  ct: string;
}

function submits(guard: Guard): { token: string; link?: string; envelope: Envelope }[] {
  return guard.requests
    .filter((request) => request.method === 'POST' && request.url.endsWith('/api/submitSealed'))
    .map((request) => (JSON.parse(request.body ?? '{}') as { data: { token: string; link?: string; envelope: Envelope } }).data);
}

function expectNoClearText(guard: Guard, secrets: readonly string[]): void {
  for (const request of guard.requests) {
    for (const secret of secrets) {
      expect(request.url, `${request.method} ${request.url}`).not.toContain(encodeURIComponent(secret));
      expect(request.body ?? '', `${request.method} ${request.url}`).not.toContain(secret);
    }
  }
}

function onlyItem(items: InboxItem[]): InboxItem {
  expect(items).toHaveLength(1);
  return items[0] as InboxItem;
}

/** Holds every request to one function until `release` is called (busy.spec's pattern). */
async function hold(page: Page, name: string): Promise<{ release: () => void }> {
  let opened = false;
  const waiting: Route[] = [];
  await page.route(`**/api/${name}`, async (route) => {
    if (opened) await route.continue();
    else waiting.push(route);
  });
  return {
    release: () => {
      opened = true;
      for (const route of waiting.splice(0)) void route.continue();
    },
  };
}

async function openCustom(page: Page, mock: Mock, slug: string): Promise<{ token: string; linkId: string }> {
  const link = await mock.seedFormLink(slug, 'custom');
  await open(page, `/f/${link.token}`);
  await expect(page.getByTestId('cl10-intro')).toBeVisible();
  return link;
}

async function next(page: Page): Promise<void> {
  await page.getByTestId('cl10-continue').click();
}

/** Every kind, answered the way a client would: one option, two options, yes, a number, a sentence. */
async function answerEverything(page: Page, number = '2.5'): Promise<void> {
  await tap(page, `cl10-option-${optionId(SINGLE, 1)}`);
  await next(page);
  await tap(page, `cl10-option-${optionId(MULTIPLE, 0)}`);
  await tap(page, `cl10-option-${optionId(MULTIPLE, 2)}`);
  await next(page);
  await tap(page, 'cl10-option-yes');
  await next(page);
  await page.getByTestId('cl10-answer-number').fill(number);
  await next(page);
  await page.getByTestId('cl10-answer-text').fill(SECRET);
  await next(page);
  await expect(page.getByTestId('cl10-review')).toBeVisible();
}

const EXPECTED_ANSWERS = [
  { questionID: SINGLE.id, value: { choices: [optionId(SINGLE, 1)] } },
  { questionID: MULTIPLE.id, value: { choices: [optionId(MULTIPLE, 0), optionId(MULTIPLE, 2)] } },
  { questionID: YES_NO.id, value: { choices: [YES_ID] } },
  { questionID: NUMBER.id, value: { number: 2.5 } },
  { questionID: TEXT.id, value: { text: SECRET } },
];

test.describe('her own form through a form link (Cl-10)', () => {
  test('every kind is answered one step at a time, reviewed, and sent as one sealed form envelope only she can open @core', async ({ page, mock, guard, slugFor }) => {
    const slug = slugFor('maria');
    const { linkId } = await openCustom(page, mock, slug);
    // The first page (D224, W1): who asks (her page identity), the form, its length, that the answers are sealed here,
    // and the first question right below, under its part.
    await expect(page.locator('.brand-head')).toContainText('Maria Beauty');
    await expect(page.getByTestId('cl10-intro')).toContainText(CUSTOM_FORM.title);
    await expect(page.getByTestId('cl10-length')).toHaveText('about 2 minutes · 2 parts');
    await expect(page.getByTestId('cl10-sealed-note')).toContainText('Only Maria can read them');
    await expect(page.getByTestId('cl10-part')).toHaveText('Part 1 of 2 · Your skin');
    await expect(page.getByTestId('cl10-step')).toHaveText('Question 1 of 5 · required');
    await expect(page.locator('h1')).toHaveText(SINGLE.text);
    // Nothing comes before the first question.
    await expect(page.getByTestId('cl10-back')).toHaveCount(0);
    await expect(page.locator('[data-testid="cl10-progress"] i.on')).toHaveCount(1);
    await tap(page, `cl10-option-${optionId(SINGLE, 1)}`);
    await next(page);
    await expect(page.getByTestId('cl10-step')).toHaveText('Question 2 of 5 · optional');
    await expect(page.locator('#page-title')).toBeFocused();
    await expect(page.getByTestId('cl10-intro')).toHaveCount(0);
    await page.getByTestId('cl10-back').click();
    // Back keeps what she chose, and the first page is the first question again.
    await expect(page.getByTestId(`cl10-option-${optionId(SINGLE, 1)}`)).toBeChecked();
    await expect(page.getByTestId('cl10-intro')).toBeVisible();

    await answerEverything(page);
    // The review groups the answers under her two headings (W6a).
    await expect(page.getByTestId('cl10-review-part-0')).toContainText('Your skin');
    await expect(page.getByTestId('cl10-review-part-1')).toContainText('Habits');
    await expect(page.getByTestId('cl10-review-part-1')).toContainText(SECRET);
    // The yes/no options are the page's own words, in the reader's language.
    await expect(page.getByTestId('cl10-review-answer-2')).toHaveText('Yes');
    await expect(page.getByTestId('cl10-review-answer-1')).toHaveText('Forehead, Around the mouth');
    await expect(page.getByTestId('cl10-review-answer-3')).toHaveText('2.5');
    await expect(page.getByTestId('cl10-review-answer-4')).toHaveText(SECRET);

    // "Send" is busy from the tap until the answer arrived, and a second tap sends nothing more.
    const held = await hold(page, 'submitSealed');
    const send = page.getByTestId('cl10-send');
    await send.click();
    await expect(send).toHaveAttribute('aria-busy', 'true');
    await expect(send.locator('.spinner')).toBeVisible();
    await send.click({ force: true });
    held.release();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    await expect(page.getByTestId('sealed-message')).toHaveText('Your answers were sealed and sent. Only Maria can read them.');
    await expect(page.locator('main')).not.toContainText(/point|score|result/i);

    // What went over the wire: the token, the link kind and the envelope, nothing readable.
    const sent = submits(guard);
    expect(sent).toHaveLength(1);
    const call = sent[0];
    expect(Object.keys(call ?? {}).sort()).toEqual(['envelope', 'link', 'token']);
    expect(call?.link).toBe('form');
    expect(call?.envelope).toMatchObject({ v: 1, suite: 'hpke-x25519-hkdf-sha256-chacha20poly1305', kind: 'form' });
    expectNoClearText(guard, [SECRET, '"answers"', SINGLE.id, optionId(SINGLE, 1), YES_ID, linkId]);

    // What her phone opens: exactly what was typed, through this link, and no points, values or results.
    const item = onlyItem(await mock.inbox(slug));
    expect(item).toMatchObject({ kind: 'form', bookingId: '', formLinkId: linkId, itemId: call?.envelope.itemId });
    expect(item.payload).toMatchObject({ schema: 1, linkId, formID: CUSTOM_FORM.formID, version: CUSTOM_FORM.version, localeId: 'en', answers: EXPECTED_ANSWERS });
    expect(Object.keys(item.payload).sort()).toEqual(['_pad', 'answers', 'formID', 'linkId', 'localeId', 'schema', 'submittedAt', 'version']);
    expect(JSON.stringify(item.payload)).not.toMatch(/points|values|score|result/i);
    expect((item.sizeBytes - 16) % 1024).toBe(0);
    const stored = await page.evaluate(() => JSON.stringify({ local: Object.fromEntries(Object.entries(localStorage)), session: Object.fromEntries(Object.entries(sessionStorage)) }));
    expect(stored).not.toContain(SECRET);
  });

  test('a required question says what is missing before it moves on; an optional one can stay blank; a number must be one', async ({ page, mock, guard, slugFor }) => {
    const slug = slugFor('maria');
    await openCustom(page, mock, slug);
    await next(page);
    const alert = page.getByRole('alert');
    await expect(alert).toHaveText('Answer this question to continue.');
    await expect(page.getByTestId('cl10-step')).toContainText('Question 1 of 5');
    await tap(page, `cl10-option-${optionId(SINGLE, 0)}`);
    await expect(alert).toHaveCount(0);
    await next(page);
    // Optional: Continue with nothing chosen.
    await next(page);
    await expect(page.getByTestId('cl10-step')).toContainText('Question 3 of 5');
    await next(page);
    await expect(alert).toHaveText('Answer this question to continue.');
    await tap(page, 'cl10-option-no');
    await next(page);
    await page.getByTestId('cl10-answer-number').fill('two');
    await next(page);
    await expect(alert).toHaveText('Enter a number, like 1.5.');
    await expect(page.getByTestId('cl10-answer-number')).toHaveAttribute('aria-invalid', 'true');
    await page.getByTestId('cl10-answer-number').fill('');
    await next(page);
    await next(page);
    await expect(page.getByTestId('cl10-review-answer-1')).toHaveText('Not answered');

    // "Change" goes to that question and, after it, straight back to the review.
    await page.getByTestId('cl10-change-1').click();
    await expect(page.getByTestId('cl10-step')).toContainText('Question 2 of 5');
    await tap(page, `cl10-option-${optionId(MULTIPLE, 1)}`);
    await next(page);
    await expect(page.getByTestId('cl10-review-answer-1')).toHaveText('Cheeks');
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    const item = onlyItem(await mock.inbox(slug));
    // A blank question has no entry at all.
    expect((item.payload['answers'] as { questionID: string }[]).map((answer) => answer.questionID)).toEqual([SINGLE.id, MULTIPLE.id, YES_NO.id]);
    expect(submits(guard)).toHaveLength(1);
  });

  test('targets are 44 px and the options are native radios and checkboxes', async ({ page, mock, slugFor }) => {
    await openCustom(page, mock, slugFor('maria'));
    await expect(page.getByRole('radiogroup')).toHaveAccessibleName(SINGLE.text);
    for (const option of SINGLE.options) {
      const box = await page.locator('label.option', { has: page.getByTestId(`cl10-option-${option.id}`) }).boundingBox();
      expect(box?.height ?? 0).toBeGreaterThanOrEqual(44);
    }
    await tap(page, `cl10-option-${optionId(SINGLE, 0)}`);
    await next(page);
    await expect(page.getByRole('group', { name: MULTIPLE.text })).toBeVisible();
    await expect(page.getByTestId(`cl10-option-${optionId(MULTIPLE, 0)}`)).toHaveAttribute('type', 'checkbox');
    for (const id of ['cl10-continue', 'cl10-back']) expect((await page.getByTestId(id).boundingBox())?.height ?? 0).toBeGreaterThanOrEqual(44);
    await next(page);
    await tap(page, 'cl10-option-yes');
    await next(page);
    await next(page);
    await next(page);
    const change = await page.getByTestId('cl10-change-0').boundingBox();
    expect(change?.height ?? 0).toBeGreaterThanOrEqual(44);
  });

  test('a failed send keeps the answers and retries with the same sealed bytes, so she receives one answer', async ({ page, mock, guard, slugFor }) => {
    const slug = slugFor('maria');
    await openCustom(page, mock, slug);
    let calls = 0;
    await page.route('**/api/submitSealed', async (route) => {
      calls += 1;
      if (calls === 1) await route.fulfill({ status: 503, contentType: 'application/json', body: JSON.stringify({ error: { status: 'UNAVAILABLE', message: 'TRY_AGAIN' } }) });
      else await route.continue();
    });
    await answerEverything(page);
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('retry-hint')).toBeInViewport();
    await expect(page.getByRole('alert')).toBeVisible();
    await expect(page.getByTestId('cl10-review-answer-4')).toHaveText(SECRET);
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    const [first, second] = submits(guard);
    expect(first?.envelope.itemId).toBe(second?.envelope.itemId);
    expect(first?.envelope.ct).toBe(second?.envelope.ct);
    onlyItem(await mock.inbox(slug));
  });

  test('an answer that arrives after another one on the same link says it is already answered', async ({ page, mock, slugFor }) => {
    await openCustom(page, mock, slugFor('maria'));
    await answerEverything(page);
    await page.route('**/api/submitSealed', (route) => route.fulfill({ status: 409, contentType: 'application/json', body: JSON.stringify({ error: { status: 'ALREADY_EXISTS', message: 'ALREADY_ANSWERED' } }) }));
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('form-link-answered')).toBeVisible();
  });
});

test.describe('the health form through a form link', () => {
  test('is the Cl-4 form, sealed as an intake with the link id and no booking, and leads nowhere after it', async ({ page, mock, guard, slugFor }) => {
    const slug = slugFor('maria');
    const { token, linkId } = await mock.seedFormLink(slug, 'health');
    await open(page, `/f/${token}`);
    await expect(page.getByTestId('submit-intake')).toBeVisible();
    await tap(page, 'answer-pregnant-no');
    await page.getByTestId('answer-allergies-latex').click();
    await tap(page, 'answer-medication-yes');
    await tap(page, 'answer-skinCondition-no');
    await tap(page, 'answer-isotretinoin-no');
    await page.getByTestId('answer-anythingElse').fill(SECRET);
    await page.getByTestId('submit-intake').click();
    await expect(page.getByTestId('sealed-message')).toBeVisible();
    await expect(page.getByTestId('back-to-appointment')).toHaveCount(0);

    const sent = submits(guard);
    expect(sent).toHaveLength(1);
    expect(sent[0]?.link).toBe('form');
    expect(sent[0]?.envelope.kind).toBe('intake');
    expectNoClearText(guard, [SECRET, 'latex', linkId]);
    const item = onlyItem(await mock.inbox(slug));
    expect(item).toMatchObject({ kind: 'intake', bookingId: '', formLinkId: linkId });
    expect(item.payload).toMatchObject({ schema: 2, bookingId: '', linkId, answers: { allergies: ['latex'], medication: true, anythingElse: SECRET } });
  });
});

test.describe('the ends of a form link', () => {
  test('expired, cancelled and already answered links each say so, with nothing to fill in', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const expired = await mock.seedFormLink(slug, 'custom', { expired: true });
    await open(page, `/f/${expired.token}`);
    await expect(page.getByTestId('form-link-expired')).toContainText('This link has expired.');
    // W8a (P6): the server names her page, so the expired link says who sent it and asks her on WhatsApp.
    await expect(page.locator('header.topbar')).toContainText('Maria');
    await expect(page.getByTestId('form-link-expired-ask')).toHaveAttribute('href', /^https:\/\/wa\.me\/5511912345678/);
    // W8c (defect #33): a link she cancelled names her the same way, says she cancelled it, and asks her on WhatsApp.
    const cancelled = await mock.seedFormLink(slug, 'custom');
    await mock.endFormLink(cancelled.token, 'cancelled');
    await open(page, `/f/${cancelled.token}`);
    await expect(page.getByTestId('form-link-cancelled')).toContainText('This link no longer works.');
    await expect(page.getByTestId('form-link-cancelled')).toContainText('Maria canceled this request.');
    await expect(page.locator('header.topbar')).toContainText('Maria');
    await expect(page.getByTestId('form-link-cancelled-ask')).toHaveAttribute('href', /^https:\/\/wa\.me\/5511912345678/);
    await expect(page.getByTestId('footer-accessibility')).toBeVisible();
    await open(page, '/f/AAAAAAAAAAAAAAAAAAAAAA');
    await expect(page.getByTestId('form-link-gone')).toContainText('This link no longer works.');
    const answered = await mock.seedFormLink(slug, 'custom', { answered: true });
    await open(page, `/f/${answered.token}`);
    await expect(page.getByTestId('form-link-answered')).toContainText('Maria already has your answers');
    // W8b (P9, D254): when it arrived, a time only.
    await expect(page.getByTestId('form-link-answered-when')).toContainText('Maria received it on');
    const health = await mock.seedFormLink(slug, 'health', { answered: true });
    await open(page, `/f/${health.token}`);
    await expect(page.getByTestId('form-link-answered')).toBeVisible();
    await expect(page.locator('input, textarea')).toHaveCount(0);
  });
});

test.describe('Arabic, right to left', () => {
  test.use({ locale: 'ar' });

  test('the steps mirror, Yes and No are Arabic, and a number typed in Arabic-Indic digits arrives as a number', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await openCustom(page, mock, slug);
    await expect(page.locator('html')).toHaveAttribute('dir', 'rtl');
    await noHorizontalScroll(page);
    // An option's check sits at the end edge: the left in Arabic.
    const card = page.locator('label.option').first();
    const cardBox = await card.boundingBox();
    const markBox = await card.locator('.mark').boundingBox();
    expect((markBox?.x ?? 0) + (markBox?.width ?? 0) / 2).toBeLessThan((cardBox?.x ?? 0) + (cardBox?.width ?? 0) / 2);
    const ar = catalog('ar');
    await tap(page, `cl10-option-${optionId(SINGLE, 2)}`);
    await next(page);
    await next(page);
    await expect(page.locator('label', { has: page.getByTestId('cl10-option-yes') })).toContainText(String(ar['common.yes']));
    await expect(page.locator('label', { has: page.getByTestId('cl10-option-no') })).toContainText(String(ar['common.no']));
    await tap(page, 'cl10-option-no');
    await next(page);
    await page.getByTestId('cl10-answer-number').fill('٢٫٥');
    await next(page);
    await next(page);
    await noHorizontalScroll(page);
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    const item = onlyItem(await mock.inbox(slug));
    expect(item.payload).toMatchObject({ localeId: 'ar' });
    expect((item.payload['answers'] as { value: unknown }[])[2]).toEqual({ questionID: NUMBER.id, value: { number: 2.5 } });
  });
});

async function scan(page: Page, label: string): Promise<void> {
  const results = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice']).analyze();
  const found = results.violations.map((violation) => `${violation.id}: ${violation.help} ${violation.nodes.slice(0, 3).map((node) => node.target.join(' ')).join(', ')}`);
  expect(found, `axe on ${label}`).toEqual([]);
}

/** Every state of the page, scanned as it stands. */
async function scanEveryState(page: Page, mock: Mock, slug: string, prefix: string): Promise<void> {
  await openCustom(page, mock, slug);
  await scan(page, `${prefix} first page, single choice`);
  await next(page);
  await expect(page.getByRole('alert')).toBeVisible();
  await scan(page, `${prefix} required error`);
  await tap(page, `cl10-option-${optionId(SINGLE, 0)}`);
  await next(page);
  await tap(page, `cl10-option-${optionId(MULTIPLE, 0)}`);
  await scan(page, `${prefix} multiple choice`);
  await next(page);
  await tap(page, 'cl10-option-yes');
  await scan(page, `${prefix} yes/no`);
  await next(page);
  await page.getByTestId('cl10-answer-number').fill('x');
  await next(page);
  await scan(page, `${prefix} number with an error`);
  await page.getByTestId('cl10-answer-number').fill('3');
  await next(page);
  await scan(page, `${prefix} text`);
  await next(page);
  await scan(page, `${prefix} review`);
  await page.getByTestId('cl10-send').click();
  await expect(page.getByTestId('form-link-done')).toBeVisible();
  await scan(page, `${prefix} done`);
  const answered = await mock.seedFormLink(slug, 'custom', { answered: true });
  await open(page, `/f/${answered.token}`);
  await scan(page, `${prefix} already answered`);
  const expired = await mock.seedFormLink(slug, 'custom', { expired: true });
  await open(page, `/f/${expired.token}`);
  await scan(page, `${prefix} expired`);
  await open(page, '/f/AAAAAAAAAAAAAAAAAAAAAA');
  await scan(page, `${prefix} gone`);
  const health = await mock.seedFormLink(slug, 'health');
  await open(page, `/f/${health.token}`);
  await expect(page.getByTestId('submit-intake')).toBeVisible();
  await scan(page, `${prefix} health form`);
  // D223: the consent on one page, what is missing, the signature's own screen, and the page once signed.
  const consent = await mock.seedFormLink(slug, 'consent', { selfie: true });
  await open(page, `/f/${consent.token}`);
  await expect(page.getByTestId('cl11-text')).toBeVisible();
  await scan(page, `${prefix} consent`);
  // Dimmed but focusable: Playwright clicks it as a finger would.
  await page.getByTestId('cl11-sign').click({ force: true });
  await expect(page.getByTestId('cl11-signature-row')).toHaveAttribute('aria-invalid', 'true');
  await scan(page, `${prefix} consent, what is missing`);
  await page.getByTestId('cl11-signer-name').fill('Ana Souza');
  await page.getByTestId('cl11-signature-row').click();
  await expect(page.getByTestId('cl11-signature-screen')).toBeVisible();
  await scan(page, `${prefix} signature screen`);
  await page.getByTestId('cl11-signature-mode').click();
  await page.getByTestId('cl11-signature-done').click();
  await expect(page.getByTestId('cl11-selfie')).toBeVisible();
  await scan(page, `${prefix} selfie step`);
  await page.goBack();
  await expect(page.getByTestId('cl11-signed-rows')).toBeVisible();
  await scan(page, `${prefix} consent, signed, selfie left`);
  const signed = await mock.seedFormLink(slug, 'consent', { answered: true });
  await open(page, `/f/${signed.token}`);
  await expect(page.getByTestId('form-link-answered')).toContainText(catalogText(prefix, 'cl11.answered.title'));
  await scan(page, `${prefix} consent already signed`);
}

/** A string of the page's catalog for the scan's language. */
function catalogText(prefix: string, key: string): string {
  return String(catalog(prefix === 'ar' ? 'ar' : 'en')[key]);
}

test.describe('axe, no violations, every state of a form link', () => {
  test.use({ reducedMotion: 'reduce' });
  test.skip(({ browserName }) => browserName !== 'chromium', 'axe runs on Chromium');
  test.skip(({ lowEnd }) => lowEnd, 'not a performance test');

  for (const locale of ['en-US', 'ar'] as const) {
    test(`light, ${locale}`, async ({ browser, mock, slugFor }) => {
      test.slow();
      const context = await browser.newContext({ locale, reducedMotion: 'reduce', viewport: { width: 390, height: 844 } });
      const page = await context.newPage();
      await scanEveryState(page, mock, slugFor('maria'), locale);
      await context.close();
    });
  }

  test('dark mode', async ({ browser, mock, slugFor }) => {
    test.slow();
    const context = await browser.newContext({ colorScheme: 'dark', reducedMotion: 'reduce', locale: 'en-US', viewport: { width: 390, height: 844 } });
    const page = await context.newPage();
    await scanEveryState(page, mock, slugFor('maria'), 'dark');
    await context.close();
  });

  test('Increase Contrast', async ({ browser, mock, slugFor }) => {
    test.slow();
    const context = await browser.newContext({ contrast: 'more', reducedMotion: 'reduce', locale: 'en-US', viewport: { width: 390, height: 844 } });
    const page = await context.newPage();
    await scanEveryState(page, mock, slugFor('maria'), 'increased contrast');
    await context.close();
  });
});

test('with Reduce Motion the sent seal does not animate', async ({ browser, mock, slugFor }) => {
  const context = await browser.newContext({ reducedMotion: 'reduce', locale: 'en-US' });
  const page = await context.newPage();
  await openCustom(page, mock, slugFor('maria'));
  await answerEverything(page);
  await page.getByTestId('cl10-send').click();
  await expect(page.getByTestId('form-link-done')).toBeVisible();
  expect(await page.locator('.seal').evaluate((element) => getComputedStyle(element).animationName)).toBe('none');
  await context.close();
});
