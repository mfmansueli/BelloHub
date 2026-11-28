// WEB-1 / D109: her own photo, published from the app, shows on her booking page in place of her initials, in light and
// dark, left to right and right to left; a page without one keeps the initials. Screenshots of each case go to the
// test's output folder for review (Chromium only: WebKit's capture injects a style the page's CSP refuses).

import { expect, open, test } from './support';
import { PHOTO } from '../mock-server/fixtures';

const hero = '.hero-head .avatar-lg';

for (const scheme of ['light', 'dark'] as const) {
  test.describe(scheme, () => {
    // The context's colour scheme, not emulateMedia: WebKit's emulateMedia injects a style the page's CSP refuses.
    test.use({ colorScheme: scheme });

    test(`her photo replaces the initials on Bk-1 (${scheme})`, async ({ page, slugFor }, testInfo) => {
      await open(page, `/${slugFor('maria-photo')}`);
      expect(await page.evaluate(() => matchMedia('(prefers-color-scheme: dark)').matches)).toBe(scheme === 'dark');
      const image = page.locator(`${hero} img`);
      await expect(image).toHaveAttribute('src', PHOTO);
      // The browser decoded it: a real picture, not a broken image.
      expect(await image.evaluate((element: HTMLImageElement) => element.complete && element.naturalWidth > 0)).toBe(true);
      await expect(page.locator(hero)).toHaveText('');
      if (testInfo.project.name === 'chromium') await page.screenshot({ path: testInfo.outputPath(`photo-${scheme}.png`), animations: 'disabled' });
    });
  });
}

test('without a photo the circle shows her initials', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria')}`);
  await expect(page.locator(`${hero} img`)).toHaveCount(0);
  await expect(page.locator(hero)).toHaveText('MB');
});

test.describe('right to left', () => {
  test.use({ locale: 'ar' });

  test('the photo shows the same in Arabic', async ({ page, slugFor }, testInfo) => {
    await open(page, `/${slugFor('maria-photo')}`);
    await expect(page.locator('html')).toHaveAttribute('dir', 'rtl');
    await expect(page.locator(`${hero} img`)).toHaveAttribute('src', PHOTO);
    if (testInfo.project.name === 'chromium') await page.screenshot({ path: testInfo.outputPath('photo-rtl.png'), animations: 'disabled' });
  });
});
