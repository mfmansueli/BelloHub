import type { Page } from '@playwright/test';

import { DEFAULTS } from './flows';
import { expect, open, test } from './support';

// JOURNEY-08 (SV-02): a returning browser (its trusted device, API.md 5.19) learns on Bk-1, before a time and the
// e-mail code, that online booking is paused for its client; booking for someone else stays one tap away.
async function rememberDevice(page: Page, slug: string, device: { token: string; expiresAt: string }): Promise<void> {
  await page.context().addInitScript(
    ([key, value]) => { window.localStorage.setItem(key ?? '', value ?? ''); },
    [`bh.device.${slug}`, JSON.stringify({ v: 1, email: DEFAULTS.email, token: device.token, expiresAt: device.expiresAt })],
  );
}

test.describe('the paused gate before the code (JOURNEY-08)', () => {
  test('a client paused at the no-show limit is told on the page, with a message and booking for someone else', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria-noshow');
    await rememberDevice(page, slug, await mock.seedDevice(slug, DEFAULTS.email, '+5511900000002'));
    await open(page, `/${slug}`);

    await expect(page.getByTestId('paused-for-you')).toBeVisible();
    await expect(page.getByTestId('book')).toHaveCount(0);
    await expect(page.getByTestId('message-pro').or(page.getByTestId('no-number'))).toBeVisible();
    await page.getByTestId('book-someone-else').click();
    await expect(page.getByTestId('continue')).toBeVisible();
  });

  test('a client she stopped by hand is told too', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria-noshow');
    await rememberDevice(page, slug, await mock.seedDevice(slug, DEFAULTS.email, '+5511900000003'));
    await open(page, `/${slug}`);
    await expect(page.getByTestId('paused-for-you')).toBeVisible();
  });

  test('a returning client in good standing sees the usual page', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria-noshow');
    await rememberDevice(page, slug, await mock.seedDevice(slug, DEFAULTS.email, '+5511987654321'));
    await open(page, `/${slug}`);
    await expect(page.getByTestId('book')).toBeVisible();
    await expect(page.getByTestId('paused-for-you')).toHaveCount(0);
  });
});
