// Not a check: one picture per approved board of the form link page (4A to 4I, design/prototype/app/proposals/
// forms-2026-12), in pt-BR. Skipped unless a folder is given:
//   BOARDS_DIR=<folder> npm run e2e -- --project=webkit test/e2e/form-boards.spec.ts

import { resolve } from 'node:path';
import type { Page } from '@playwright/test';

import { CUSTOM_FORM } from '../mock-server/fixtures';
import { expect, open, tap, test } from './support';

const folder = process.env['BOARDS_DIR'] ?? '';
// Her headings are not steps: the steps are the questions she answers.
const optionId = (question: number, index: number): string => CUSTOM_FORM.questions.filter((item) => item.kind !== 'section')[question]?.options[index]?.id ?? '';

async function shot(page: Page, code: string): Promise<void> {
  await page.screenshot({ path: resolve(folder, `board-${code}.png`) });
}

test.describe('the boards of the form link page', () => {
  // WebKit's screenshot adds a style of its own, which the page's CSP refuses (support.ts has the same quirk).
  test.use({ locale: 'pt-BR', reducedMotion: 'reduce', bypassCSP: true });
  test.skip(folder === '', 'set BOARDS_DIR to save the pictures');

  test('answering, from the link to the sent answer', async ({ page, mock, slugFor }) => {
    const link = await mock.seedFormLink(slugFor('maria'), 'custom');
    await open(page, `/f/${link.token}`);
    await expect(page.getByTestId('cl10-intro')).toBeVisible();
    // D224 (W1): the first page is the first question, so 4A and 4B are one picture now.
    await expect(page.getByTestId('cl10-step')).toBeVisible();
    await shot(page, '4A');
    const next = () => page.getByTestId('cl10-continue').click();
    await next();
    await expect(page.getByRole('alert')).toBeVisible();
    await shot(page, '4C');
    await tap(page, `cl10-option-${optionId(0, 1)}`);
    await next();
    await tap(page, `cl10-option-${optionId(1, 0)}`);
    await tap(page, `cl10-option-${optionId(1, 1)}`);
    await next();
    await tap(page, 'cl10-option-no');
    await next();
    await page.getByTestId('cl10-answer-number').fill('2');
    await next();
    await next();
    await expect(page.getByTestId('cl10-review')).toBeVisible();
    await shot(page, '4D');
    let calls = 0;
    await page.route('**/api/submitSealed', async (route) => {
      calls += 1;
      if (calls === 1) await route.abort('internetdisconnected');
      else await route.continue();
    });
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('retry-hint')).toBeInViewport();
    await shot(page, '4F');
    await page.getByTestId('cl10-send').click();
    await expect(page.getByTestId('form-link-done')).toBeVisible();
    await shot(page, '4E');
  });

  test('the ends of a link', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const answered = await mock.seedFormLink(slug, 'custom', { answered: true });
    await open(page, `/f/${answered.token}`);
    await expect(page.getByTestId('form-link-answered')).toBeVisible();
    await shot(page, '4G');
    const expired = await mock.seedFormLink(slug, 'custom', { expired: true });
    await open(page, `/f/${expired.token}`);
    await expect(page.getByTestId('form-link-expired')).toBeVisible();
    await shot(page, '4H');
    await open(page, '/f/AAAAAAAAAAAAAAAAAAAAAA');
    await expect(page.getByTestId('form-link-gone')).toBeVisible();
    await shot(page, '4I');
  });
});
