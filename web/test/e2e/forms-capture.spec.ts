// Not a check: one picture per web board (W*) of the forms canvas, in pt-BR (the forms capture pass, 2026-12-10).
// Skipped unless a folder is given:  WEB_SHOTS_DIR=<folder> scripts/test-web.sh e2e --project=webkit test/e2e/forms-capture.spec.ts
// A step that fails is written to missed.txt and the walk goes on: this proves nothing.

import { appendFileSync } from 'node:fs';
import { resolve } from 'node:path';
import type { Page } from '@playwright/test';

import { open, test } from './support';

const folder = process.env['WEB_SHOTS_DIR'] ?? '';

async function shot(page: Page, code: string): Promise<void> {
  await page.screenshot({ path: resolve(folder, `${code}.png`), fullPage: true });
}

async function attempt(code: string, step: () => Promise<void>): Promise<void> {
  try {
    await step();
  } catch (error) {
    appendFileSync(resolve(folder, 'missed.txt'), `${code}: ${String(error).split('\n')[0] ?? ''}\n`);
  }
}

async function drawSignature(page: Page): Promise<void> {
  const pad = page.getByTestId('cl11-signature-pad');
  const box = await pad.boundingBox();
  if (box === null) throw new Error('no pad');
  await page.mouse.move(box.x + box.width * 0.15, box.y + box.height * 0.6);
  await page.mouse.down();
  for (let step = 1; step <= 12; step += 1) await page.mouse.move(box.x + box.width * (0.15 + step * 0.05), box.y + box.height * (0.6 - (step % 2) * 0.25));
  await page.mouse.up();
}

test.describe('the web boards of the forms canvas', () => {
  test.use({ locale: 'pt-BR', reducedMotion: 'reduce', bypassCSP: true, colorScheme: 'dark' });
  test.skip(folder === '', 'set WEB_SHOTS_DIR to save the pictures');
  test.beforeEach(({ page }) => { page.setDefaultTimeout(6000); });

  test('a form, from the first page to the end', async ({ page, mock, slugFor }) => {
    const link = await mock.seedFormLink(slugFor('maria'), 'custom');
    await open(page, `/f/${link.token}`);
    await attempt('W1', async () => { await page.getByTestId('cl10-step').waitFor(); await shot(page, 'W1'); });
    await attempt('W2a', async () => {
      await page.locator('[data-testid^="cl10-option-"]').first().click();
      await page.getByTestId('cl10-continue').click();
      await page.getByTestId('cl10-step').waitFor();
      await shot(page, 'W2a');
    });
    await attempt('W6a', async () => {
      for (let index = 0; index < 8 && (await page.getByTestId('cl10-review').count()) === 0; index += 1) {
        const choice = page.locator('[data-testid^="cl10-option-"]').first();
        if ((await choice.count()) > 0 && !(await choice.isChecked().catch(() => false))) await choice.click().catch(() => undefined);
        const number = page.getByTestId('cl10-answer-number');
        if ((await number.count()) > 0) await number.fill('2');
        await page.getByTestId('cl10-continue').click().catch(() => undefined);
      }
      await page.getByTestId('cl10-review').waitFor({ timeout: 3000 });
      await shot(page, 'W6a');
    });
    await attempt('W6b', async () => {
      await page.getByTestId('cl10-send').click();
      await page.getByTestId('form-link-done').waitFor();
      await shot(page, 'W6b');
    });
  });

  test('photos and files', async ({ page, mock, slugFor }) => {
    const link = await mock.seedFormLink(slugFor('maria'), 'requests', {});
    await open(page, `/f/${link.token}`);
    await attempt('W3a', async () => { await page.getByTestId('req-photo-details').waitFor(); await shot(page, 'W3a'); });
    await attempt('W3b', async () => {
      await page.getByTestId('cl10-continue').click();
      await page.getByTestId('req-photo-error').waitFor();
      await shot(page, 'W3b-error');
    });
  });

  test('a signature at the end of a form (W5)', async ({ page, mock, slugFor }) => {
    const link = await mock.seedFormLink(slugFor('maria'), 'signed');
    await open(page, `/f/${link.token}`);
    await attempt('W5', async () => { await page.getByTestId('cl11-signature-row').waitFor({ timeout: 4000 }); await shot(page, 'W5'); });
  });

  test('a consent: the page, the signature, the selfie', async ({ page, mock, slugFor }) => {
    const link = await mock.seedFormLink(slugFor('maria'), 'consent', { selfie: true });
    await open(page, `/f/${link.token}`);
    await attempt('W7', async () => { await page.getByTestId('cl11-text').waitFor(); await shot(page, 'W7'); });
    await attempt('W7-missing', async () => { await page.getByTestId('cl11-sign').click(); await shot(page, 'W7-missing'); });
    await attempt('W7-assinar', async () => {
      await page.getByTestId('cl11-signer-name').fill('Ana');
      await page.getByTestId('cl11-agree').check();
      await page.getByTestId('cl11-signature-row').click();
      await page.getByTestId('cl11-signature-screen').waitFor();
      await shot(page, 'W7-assinar-vazio');
      await drawSignature(page);
      await shot(page, 'W7-assinar');
      await page.getByTestId('cl11-signature-done').click();
      await shot(page, 'W7-feito');
    });
  });

  test('the ends of a link', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    for (const [code, state, how] of [['W8a', { expired: true }, ''], ['W8b', { answered: true }, ''], ['W8c', {}, 'cancelled']] as const) {
      await attempt(code, async () => {
        const link = await mock.seedFormLink(slug, 'custom', state);
        if (how !== '') await mock.endFormLink(link.token, how);
        await open(page, `/f/${link.token}`);
        await page.waitForTimeout(800);
        await shot(page, code);
      });
    }
    await attempt('W8d', async () => {
      const link = await mock.seedFormLink(slug, 'health');
      await open(page, `/f/${link.token}`);
      await page.route('**/api/submitSealed', (route) => route.abort('internetdisconnected'));
      await shot(page, 'W8d-before');
    });
  });
});
