// Leaving a form (docs/10 section 5): the browser's Back goes to the step before, answers are never lost without
// asking, and a link that ends meanwhile keeps them on the screen. Nothing of it is stored or put in the address.

import AxeBuilder from '@axe-core/playwright';
import type { Dialog, Page } from '@playwright/test';

import { CUSTOM_FORM } from '../mock-server/fixtures';
import { expect, noHorizontalScroll, open, tap, test, type Mock } from './support';

const SECRET = 'SECRET-ANSWER-9d41c7';
const HOUR = 60;
const BEFORE = '/help';
const optionId = (question: number, index: number): string => CUSTOM_FORM.questions[question]?.options[index]?.id ?? '';

/** A page, then the form: Back has somewhere to go, and a full page load to get there. */
async function openAfterAnotherPage(page: Page, path: string): Promise<void> {
  await open(page, BEFORE);
  await open(page, path);
}

async function openCustom(page: Page, mock: Mock, slug: string): Promise<string> {
  const { token } = await mock.seedFormLink(slug, 'custom');
  await openAfterAnotherPage(page, `/f/${token}`);
  await expect(page.getByTestId('cl10-intro')).toBeVisible();
  return token;
}

const next = (page: Page): Promise<void> => page.getByTestId('cl10-continue').click();
const isOn = (page: Page, number: number): Promise<void> => expect(page.getByTestId('cl10-step')).toContainText(`Question ${String(number)} of 5`);

async function answerThree(page: Page): Promise<void> {
  await page.getByTestId('cl10-start').click();
  await tap(page, `cl10-option-${optionId(0, 1)}`);
  await next(page);
  await tap(page, `cl10-option-${optionId(1, 0)}`);
  await next(page);
  await tap(page, 'cl10-option-yes');
}

async function answerAll(page: Page): Promise<void> {
  await answerThree(page);
  await next(page);
  await page.getByTestId('cl10-answer-number').fill('2.5');
  await next(page);
  await page.getByTestId('cl10-answer-text').fill(SECRET);
  await next(page);
  await expect(page.getByTestId('cl10-review')).toBeVisible();
}

async function answerHealth(page: Page): Promise<void> {
  await tap(page, 'answer-pregnant-no');
  await page.getByTestId('answer-allergies-latex').click();
  await tap(page, 'answer-medication-yes');
  await tap(page, 'answer-skinCondition-no');
  await tap(page, 'answer-isotretinoin-no');
  await page.getByTestId('answer-anythingElse').fill(SECRET);
}

/** Nothing typed or chosen is in the address, the history entry or any storage. */
async function expectNothingKept(page: Page): Promise<void> {
  const kept = await page.evaluate(() =>
    JSON.stringify({ url: window.location.href, state: window.history.state as unknown, local: Object.fromEntries(Object.entries(localStorage)), session: Object.fromEntries(Object.entries(sessionStorage)) }),
  );
  expect(kept).not.toContain(SECRET);
  expect(kept).not.toContain(optionId(0, 1));
  expect(kept).not.toContain('latex');
  const state = await page.evaluate(() => window.history.state as Record<string, unknown> | null);
  expect(Object.keys(state ?? {}).filter((key) => key !== 'bhStep')).toEqual([]);
}

/** Every warning of the browser itself, answered with "stay". */
function watchWarnings(page: Page): string[] {
  const seen: string[] = [];
  page.on('dialog', (dialog: Dialog) => {
    seen.push(dialog.type());
    void dialog.dismiss();
  });
  return seen;
}

async function scan(page: Page): Promise<void> {
  const results = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice']).analyze();
  expect(results.violations.map((violation) => `${violation.id}: ${violation.help}`)).toEqual([]);
}

test.describe("the browser's Back inside her own form", () => {
  test('goes to the step before with every answer kept, and Forward returns', async ({ page, mock, slugFor }) => {
    const token = await openCustom(page, mock, slugFor('maria'));
    await answerThree(page);
    await isOn(page, 3);
    await page.goBack();
    await isOn(page, 2);
    await expect(page.getByTestId(`cl10-option-${optionId(1, 0)}`)).toBeChecked();
    await expect(page.locator('#page-title')).toBeFocused();
    await page.goBack();
    await isOn(page, 1);
    await expect(page.getByTestId(`cl10-option-${optionId(0, 1)}`)).toBeChecked();
    await page.goForward();
    await isOn(page, 2);
    expect(new URL(page.url()).pathname).toBe(`/f/${token}`);
    await expectNothingKept(page);
  });

  test('the page\'s own Back and the browser\'s share one trail', async ({ page, mock, slugFor }) => {
    await openCustom(page, mock, slugFor('maria'));
    await answerThree(page);
    await page.getByTestId('cl10-back').click();
    await isOn(page, 2);
    await page.goBack();
    await isOn(page, 1);
    await page.goBack();
    await expect(page.getByTestId('cl10-intro')).toBeVisible();
  });

  test('from the review it goes to the last question; after "Change" it goes back to the review', async ({ page, mock, slugFor }) => {
    await openCustom(page, mock, slugFor('maria'));
    await answerAll(page);
    await page.getByTestId('cl10-change-1').click();
    await isOn(page, 2);
    await page.goBack();
    await expect(page.getByTestId('cl10-review')).toBeVisible();
    await page.goBack();
    await isOn(page, 5);
    await expect(page.getByTestId('cl10-answer-text')).toHaveValue(SECRET);
    await page.goBack();
    await isOn(page, 4);
    // Not "back to the review": the change was over.
    await next(page);
    await isOn(page, 5);
    await expectNothingKept(page);
  });

  test('the skip link changes no step', async ({ page, mock, slugFor }) => {
    await openCustom(page, mock, slugFor('maria'));
    await answerThree(page);
    await page.evaluate(() => { document.querySelector<HTMLAnchorElement>('a.skip')?.click(); });
    await isOn(page, 3);
    await page.goBack();
    await page.goBack();
    await isOn(page, 2);
  });
});

test.describe('leaving a form', () => {
  test('from the first step with answers it asks; staying keeps them, leaving goes to the page before', async ({ page, mock, slugFor }) => {
    const warnings = watchWarnings(page);
    await openCustom(page, mock, slugFor('maria'));
    await answerThree(page);
    for (let step = 0; step < 4; step += 1) {
      await page.goBack();
    }
    const sheet = page.getByTestId('form-leave');
    await expect(sheet).toBeVisible();
    await expect(page.getByTestId('form-leave-stay')).toBeFocused();
    await page.getByTestId('form-leave-stay').click();
    await expect(sheet).toBeHidden();
    await page.getByTestId('cl10-start').click();
    await expect(page.getByTestId(`cl10-option-${optionId(0, 1)}`)).toBeChecked();
    await page.goBack();
    await page.goBack();
    await expect(sheet).toBeVisible();
    await expectNothingKept(page);
    await page.getByTestId('form-leave-go').click();
    await page.waitForURL(`**${BEFORE}`);
    // The page asked, so the browser does not ask again.
    expect(warnings).toEqual([]);
  });

  test('Escape stays', async ({ page, mock, slugFor }) => {
    await openCustom(page, mock, slugFor('maria'));
    await answerThree(page);
    for (let step = 0; step < 4; step += 1) await page.goBack();
    await expect(page.getByTestId('form-leave')).toBeVisible();
    await page.keyboard.press('Escape');
    await expect(page.getByTestId('form-leave')).toBeHidden();
    await page.getByTestId('cl10-start').click();
    await expect(page.getByTestId(`cl10-option-${optionId(0, 1)}`)).toBeChecked();
  });

  test('without answers it leaves without asking', async ({ page, mock, slugFor }) => {
    await openCustom(page, mock, slugFor('maria'));
    await page.getByTestId('cl10-start').click();
    await page.goBack();
    await expect(page.getByTestId('cl10-intro')).toBeVisible();
    await page.evaluate(() => { window.history.back(); });
    await page.waitForURL(`**${BEFORE}`);
  });

  test('a link of the page asks first', async ({ page, mock, slugFor }) => {
    await openCustom(page, mock, slugFor('maria'));
    await answerAll(page);
    await page.getByTestId('footer-accessibility').click();
    await expect(page.getByTestId('form-leave')).toBeVisible();
    await page.getByTestId('form-leave-stay').click();
    await expect(page.getByTestId('cl10-review-answer-4')).toHaveText(SECRET);
    await page.getByTestId('footer-accessibility').click();
    await page.getByTestId('form-leave-go').click();
    await page.waitForURL('**/accessibility');
  });

  test('a refresh and a closed tab warn only with answers', async ({ page, mock, slugFor }) => {
    const warnings = watchWarnings(page);
    await openCustom(page, mock, slugFor('maria'));
    await page.getByTestId('cl10-start').click();
    await page.reload();
    await expect(page.getByTestId('cl10-intro')).toBeVisible();
    expect(warnings).toEqual([]);
    await answerThree(page);
    await page.close({ runBeforeUnload: true });
    await expect.poll(() => warnings).toEqual(['beforeunload']);
    await isOn(page, 3);
  });

  test('after a refresh on a later step, the form starts again and one Back leaves', async ({ page, mock, slugFor }) => {
    await openCustom(page, mock, slugFor('maria'));
    page.on('dialog', (dialog) => void dialog.accept());
    await answerThree(page);
    await page.reload();
    await expect(page.getByTestId('cl10-intro')).toBeVisible();
    await expect.poll(() => page.evaluate(() => (window.history.state as { bhStep?: number } | null)?.bhStep)).toBe(0);
    await page.goBack();
    await page.waitForURL(`**${BEFORE}`);
  });

  test('once sent, one Back leaves', async ({ page, mock, slugFor }) => {
    const warnings = watchWarnings(page);
    await openCustom(page, mock, slugFor('maria'));
    await answerAll(page);
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    await expect.poll(() => page.evaluate(() => (window.history.state as { bhStep?: number } | null)?.bhStep)).toBe(0);
    await page.goBack();
    await page.waitForURL(`**${BEFORE}`);
    expect(warnings).toEqual([]);
  });

  test('the health form of a visit asks the same way', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 50 * HOUR });
    await openAfterAnotherPage(page, `/m/${token}/form`);
    await answerHealth(page);
    await expectNothingKept(page);
    await page.goBack();
    await expect(page.getByTestId('form-leave')).toBeVisible();
    await page.getByTestId('form-leave-stay').click();
    await expect(page.getByTestId('form-leave')).toBeHidden();
    await expect(page.getByTestId('answer-anythingElse')).toHaveValue(SECRET);
    await page.goBack();
    await page.getByTestId('form-leave-go').click();
    await page.waitForURL(`**${BEFORE}`);
  });

  test('the health form without answers leaves at once, also inside the app', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 50 * HOUR });
    await open(page, `/m/${token}`);
    await page.locator(`a[href="/m/${token}/form"]`).first().click();
    await expect(page.getByTestId('submit-intake')).toBeVisible();
    await page.goBack();
    await expect(page.getByTestId('submit-intake')).toHaveCount(0);
    expect(new URL(page.url()).pathname).toBe(`/m/${token}`);
  });
});

async function openCheckIn(page: Page, mock: Mock, slug: string): Promise<void> {
  const { token } = await mock.seed({ slug, startsInMinutes: -24 * HOUR, status: 'completed', checkIn: true });
  await openAfterAnotherPage(page, `/m/${token}/checkin`);
  await expect(page.getByTestId('checkin-note')).toBeVisible();
}

test.describe('leaving the check-in', () => {
  test('Back with a note asks; staying keeps it, leaving goes to the page before', async ({ page, mock, slugFor }) => {
    const warnings = watchWarnings(page);
    await openCheckIn(page, mock, slugFor('maria'));
    await page.getByTestId('checkin-note').fill(SECRET);
    await page.goBack();
    await expect(page.getByTestId('form-leave')).toBeVisible();
    await page.getByTestId('form-leave-stay').click();
    await expect(page.getByTestId('form-leave')).toBeHidden();
    await expect(page.getByTestId('checkin-note')).toHaveValue(SECRET);
    await expectNothingKept(page);
    await page.goBack();
    await page.getByTestId('form-leave-go').click();
    await page.waitForURL(`**${BEFORE}`);
    expect(warnings).toEqual([]);
  });

  test('a feeling alone counts; a page left untouched does not', async ({ page, mock, slugFor }) => {
    await openCheckIn(page, mock, slugFor('maria'));
    await page.goBack();
    await page.waitForURL(`**${BEFORE}`);
    await openCheckIn(page, mock, slugFor('maria'));
    await tap(page, 'feeling-okay');
    await page.goBack();
    await expect(page.getByTestId('form-leave')).toBeVisible();
  });

  test('once sent, one Back leaves', async ({ page, mock, slugFor }) => {
    await openCheckIn(page, mock, slugFor('maria'));
    await tap(page, 'feeling-good');
    await page.getByTestId('checkin-note').fill(SECRET);
    await page.getByTestId('send-checkin').click();
    await expect(page.getByTestId('checkin-reply')).toBeVisible();
    await expect.poll(() => page.evaluate(() => (window.history.state as { bhStep?: number } | null)?.bhStep)).toBe(0);
    await page.goBack();
    await page.waitForURL(`**${BEFORE}`);
  });
});

test.describe('the link ends while she is writing', () => {
  for (const how of ['cancelled', 'expired'] as const) {
    test(`her own form, ${how}: the words of the link's end, her answers to copy, the way to the professional`, async ({ page, mock, slugFor }) => {
      const token = await openCustom(page, mock, slugFor('maria'));
      await answerAll(page);
      await mock.endFormLink(token, how);
      await page.getByTestId('cl10-send').click();
      const ended = page.getByTestId(how === 'cancelled' ? 'form-ended-gone' : 'form-ended-expired');
      await expect(ended).toContainText(how === 'cancelled' ? 'This link no longer works.' : 'This link has expired.');
      await expect(page.locator('#page-title')).toBeFocused();
      await expect(page.getByTestId('kept-answers')).toContainText(SECRET);
      await expect(page.getByTestId('kept-answers').locator('li')).toHaveCount(5);
      await expect(page.locator('main')).not.toContainText(/try again/i);
      await expect(page.getByTestId('cl10-send')).toHaveCount(0);
      await expect(page.getByTestId('message-pro')).toBeVisible();
      await expectNothingKept(page);
      expect(await page.getByTestId('message-pro').getAttribute('href')).not.toContain(SECRET);
      // Back asks; it never shows a question that cannot be sent.
      await page.goBack();
      await expect(page.getByTestId('form-leave')).toBeVisible();
      await page.getByTestId('form-leave-stay').click();
      await expect(page.getByTestId('kept-answers')).toContainText(SECRET);
    });
  }

  test('the answers are copied on request, or selected when the browser refuses', async ({ page, mock, slugFor }) => {
    await page.addInitScript(() => {
      const box = window as unknown as { copied: string; refuse: boolean };
      box.refuse = false;
      Object.defineProperty(navigator, 'clipboard', {
        value: {
          writeText: (text: string) => {
            if (box.refuse) return Promise.reject(new Error('blocked'));
            box.copied = text;
            return Promise.resolve();
          },
        },
      });
    });
    const token = await openCustom(page, mock, slugFor('maria'));
    await answerAll(page);
    await mock.endFormLink(token, 'cancelled');
    await page.getByTestId('cl10-send').click();
    await page.getByTestId('copy-answers').click();
    await expect(page.getByTestId('copy-answers-status')).toHaveText('Answers copied.');
    expect(await page.evaluate(() => (window as unknown as { copied: string }).copied)).toContain(`\n${SECRET}`);
    await page.evaluate(() => { (window as unknown as { refuse: boolean }).refuse = true; });
    await page.getByTestId('copy-answers').click();
    await expect(page.getByTestId('copy-answers-status')).toContainText('copy them by hand');
    expect(await page.evaluate(() => window.getSelection()?.toString() ?? '')).toContain(SECRET);
  });

  test('the health form of a form link', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seedFormLink(slugFor('maria'), 'health');
    await openAfterAnotherPage(page, `/f/${token}`);
    await answerHealth(page);
    await mock.endFormLink(token, 'expired');
    await page.getByTestId('submit-intake').click();
    await expect(page.getByTestId('form-ended-expired')).toContainText('Ask the person who sent it for a new one');
    await expect(page.getByTestId('kept-answers')).toContainText(SECRET);
    await expect(page.locator('main')).not.toContainText(/try again/i);
  });

  test('the health form of a visit that was cancelled', async ({ page, mock, slugFor }) => {
    const { token, bookingId } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 50 * HOUR });
    await openAfterAnotherPage(page, `/m/${token}/form`);
    await answerHealth(page);
    await mock.setStatus(bookingId, 'cancelledByPro');
    await page.getByTestId('submit-intake').click();
    await expect(page.getByTestId('form-ended-notActive')).toBeVisible();
    await expect(page.getByTestId('kept-answers')).toContainText(SECRET);
    await expect(page.getByTestId('message-pro')).toBeVisible();
    await expect(page.locator('main')).not.toContainText(/try again/i);
  });

  test('the check-in of a visit that is not on any more: what happened, what she wrote, never "try again"', async ({ page, mock, slugFor }) => {
    await openCheckIn(page, mock, slugFor('maria'));
    await tap(page, 'feeling-irritated');
    await page.getByTestId('checkin-note').fill(SECRET);
    await page.route('**/api/submitSealed', (route) => route.fulfill({ status: 400, contentType: 'application/json', body: JSON.stringify({ error: { status: 'FAILED_PRECONDITION', message: 'NOT_ALLOWED' } }) }));
    await page.getByTestId('send-checkin').click();
    await expect(page.getByTestId('form-ended-notActive')).toBeVisible();
    await expect(page.getByTestId('kept-answers')).toContainText(SECRET);
    await expect(page.getByTestId('message-pro')).toBeVisible();
    await expect(page.locator('main')).not.toContainText(/try again/i);
    await page.goBack();
    await expect(page.getByTestId('form-leave')).toBeVisible();
  });

  test('the check-in of a link that expired', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await openCheckIn(page, mock, slug);
    await tap(page, 'feeling-good');
    await page.route('**/api/submitSealed', (route) => route.fulfill({ status: 404, contentType: 'application/json', body: JSON.stringify({ error: { status: 'NOT_FOUND', message: 'TOKEN_EXPIRED', details: { slug } } }) }));
    await page.getByTestId('send-checkin').click();
    await expect(page.getByTestId('form-ended-expired')).toBeVisible();
    await expect(page.getByTestId('kept-answers')).toContainText('Great');
  });

  test('the health form of a visit whose link expired leads to the booking page, and asks before it', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR });
    await openAfterAnotherPage(page, `/m/${token}/form`);
    await answerHealth(page);
    await page.route('**/api/submitSealed', (route) => route.fulfill({ status: 404, contentType: 'application/json', body: JSON.stringify({ error: { status: 'NOT_FOUND', message: 'TOKEN_EXPIRED', details: { slug } } }) }));
    await page.getByTestId('submit-intake').click();
    await expect(page.getByTestId('form-ended-expired')).toContainText('This link was for a visit that is over.');
    await page.getByTestId('expired-book').click();
    await expect(page.getByTestId('form-leave')).toBeVisible();
    await page.getByTestId('form-leave-go').click();
    await page.waitForURL(`**/${slug}`);
  });

  test('answers the server always refuses say so, with no "try again"', async ({ page, mock, slugFor }) => {
    await openCustom(page, mock, slugFor('maria'));
    await answerAll(page);
    await page.route('**/api/submitSealed', (route) => route.fulfill({ status: 400, contentType: 'application/json', body: JSON.stringify({ error: { status: 'INVALID_ARGUMENT', message: 'KIND_MISMATCH' } }) }));
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('send-refused')).toBeInViewport();
    await expect(page.getByTestId('message-pro')).toBeVisible();
    await expect(page.getByTestId('cl10-review-answer-4')).toHaveText(SECRET);
    await expect(page.locator('main')).not.toContainText(/try again/i);
  });
});

test.describe('her words on an Arabic page', () => {
  test.use({ locale: 'ar' });

  test('keep their own direction, carry no guessed language, and the new screens hold', async ({ page, mock, slugFor }) => {
    const token = await openCustom(page, mock, slugFor('maria'));
    const words = (text: string) => page.locator('bdi[dir="auto"]', { hasText: text }).first();
    const check = async (text: string): Promise<void> => {
      await expect(words(text)).toHaveCSS('direction', 'ltr');
      expect(await words(text).getAttribute('lang')).toBeNull();
    };
    await check(CUSTOM_FORM.title);
    await check(CUSTOM_FORM.details);
    await page.getByTestId('cl10-start').click();
    await check(CUSTOM_FORM.questions[0]?.text ?? '');
    await check(CUSTOM_FORM.questions[0]?.options[0]?.text ?? '');
    await page.goBack();
    await answerAll(page);
    await check(CUSTOM_FORM.questions[4]?.text ?? '');
    await mock.endFormLink(token, 'cancelled');
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('kept-answers')).toBeVisible();
    await noHorizontalScroll(page);
    await page.goBack();
    await expect(page.getByTestId('form-leave')).toBeVisible();
    await noHorizontalScroll(page);
  });
});

test.describe('axe on the end and the question', () => {
  test.use({ reducedMotion: 'reduce' });
  test.skip(({ browserName }) => browserName !== 'chromium', 'axe runs on Chromium');

  for (const colorScheme of ['light', 'dark'] as const) {
    test(colorScheme, async ({ page, mock, slugFor }) => {
      await page.emulateMedia({ colorScheme, reducedMotion: 'reduce' });
      const token = await openCustom(page, mock, slugFor('maria'));
      await answerAll(page);
      await page.getByTestId('footer-accessibility').click();
      await expect(page.getByTestId('form-leave')).toBeVisible();
      await scan(page);
      await page.getByTestId('form-leave-stay').click();
      await mock.endFormLink(token, 'cancelled');
      await page.getByTestId('cl10-send').click();
      await expect(page.getByTestId('kept-answers')).toBeVisible();
      await scan(page);
    });
  }
});
