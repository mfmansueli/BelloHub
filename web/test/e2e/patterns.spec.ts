// D109: the booking pages follow the app's button and choice pattern. Every screen a client walks shows at most one
// primary button; destructive actions use the destructive levels; fixed short choices use the native controls; a
// focused field shows focus on its own border. Screenshots of the changed screens (pt-BR and German, light and dark,
// 320 px) go to each test's output folder for review.

import type { Page } from '@playwright/test';

import { chooseService, chooseSlot, fillYou } from './flows';
import { expect, noHorizontalScroll, open, test } from './support';

const HOUR = 60;

async function visiblePrimaries(page: Page): Promise<number> {
  return page.locator('.btn-primary:visible').count();
}

async function onePrimary(page: Page, screen: string): Promise<void> {
  expect(await visiblePrimaries(page), `primary buttons on ${screen}`).toBeLessThanOrEqual(1);
}

test('the booking steps show at most one primary each, and Verify stays the one while she edits the e-mail', async ({ page, slugFor }) => {
  const slug = slugFor('maria');
  await open(page, `/${slug}`);
  await onePrimary(page, 'Bk-1');
  await page.getByTestId('service-brazilian').click();
  await onePrimary(page, 'Bk-2');
  await page.getByTestId('continue').click();
  await chooseSlot(page);
  await onePrimary(page, 'Bk-5');
  await fillYou(page);
  await expect(page.getByTestId('code')).toBeVisible();
  await onePrimary(page, 'Bk-6');
  await page.getByTestId('change-email').click();
  await expect(page.getByTestId('save-email')).toHaveClass(/btn-secondary/);
  await onePrimary(page, 'Bk-6 editing the e-mail');
});

test('a list that grows gets a search: from eight services Bk-2 filters them, ignoring case and accents', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria')}/service`);
  await expect(page.getByTestId('option-brazilian')).toBeVisible();
  await expect(page.getByTestId('service-search')).toHaveCount(0);

  await open(page, `/${slugFor('maria-many')}/service`);
  const search = page.getByTestId('service-search');
  await search.fill('DEPILACAO');
  await expect(page.getByTestId('option-laser')).toBeVisible();
  await expect(page.getByTestId('option-glow')).toHaveCount(0);
  await search.fill('zzz');
  await expect(page.getByTestId('service-no-match')).toContainText('zzz');
  await search.fill('');
  await expect(page.getByTestId('option-peel')).toBeVisible();
  await expect(page.getByTestId('option-glow')).toBeVisible();
  await page.getByTestId('option-skin').click();
  await expect(page.getByTestId('continue')).toBeEnabled();
});

test('a focused field shows focus on its own border, with no second ring', async ({ page, slugFor }) => {
  await chooseService(page, slugFor('maria'));
  await chooseSlot(page);
  const name = page.getByTestId('name');
  await name.focus();
  const style = await name.evaluate((element) => {
    const computed = getComputedStyle(element);
    const probe = document.createElement('span');
    probe.style.color = 'var(--rose-text)';
    document.body.append(probe);
    const rose = getComputedStyle(probe).color;
    probe.remove();
    return { border: computed.borderTopColor, rose, outline: computed.outlineStyle, shadow: computed.boxShadow };
  });
  expect(style.border).toBe(style.rose);
  expect(style.outline).toBe('none');
  expect(style.shadow).toContain('inset');
});

test('cancelling: Reschedule instead is the one primary, Cancel is destructive, the reason is a native picker', async ({ page, mock, slugFor }) => {
  const slug = slugFor('maria');
  const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR });
  await open(page, `/m/${token}`);
  await onePrimary(page, 'Bk-9');
  await page.getByTestId('cancel').click();
  await expect(page.getByTestId('confirm-cancel')).toHaveClass(/btn-destructive/);
  await expect(page.getByTestId('reschedule-instead')).toHaveClass(/btn-primary/);
  await onePrimary(page, 'Cl-6');
  await expect(page.getByTestId('reason')).toHaveJSProperty('tagName', 'SELECT');
  await expect(page.getByTestId('reason')).toHaveValue('');
});

test('my data: asking to delete is destructive, and its last step is the red confirmation', async ({ page, mock, slugFor }) => {
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 50 * HOUR });
  await open(page, `/m/${token}/data`);
  // CV-LK2 (D282): a row of the request list, its words in the destructive colour.
  await expect(page.getByTestId('ask-delete')).toHaveClass(/row-danger/);
  await onePrimary(page, 'Cl-7');
  await page.getByTestId('ask-delete').click();
  await expect(page.getByTestId('send-request')).toHaveClass(/btn-destructive-confirm/);
  expect(await visiblePrimaries(page)).toBe(0);
});

for (const [locale, scheme] of [['pt-BR', 'dark'], ['de', 'light'], ['de', 'dark']] as const) {
  test.describe(`${locale}, ${scheme}, 320 px`, () => {
    test.use({ locale, colorScheme: scheme, viewport: { width: 320, height: 720 } });

    test('the changed screens fit and keep the pattern', async ({ page, mock, slugFor }, testInfo) => {
      test.skip(testInfo.project.name !== 'chromium', 'screenshots once');
      await open(page, `/${slugFor('maria-many')}/service`);
      await page.getByTestId('service-search').fill('zzz');
      await expect(page.getByTestId('service-no-match')).toBeVisible();
      await noHorizontalScroll(page);
      await page.screenshot({ path: testInfo.outputPath('service-search.png'), animations: 'disabled' });

      const slug = slugFor('maria');
      await open(page, `/${slug}/service`);
      await page.getByTestId('option-brazilian').click();
      await page.getByTestId('guests-2').check();
      await noHorizontalScroll(page);
      await page.locator('fieldset', { has: page.getByTestId('guests-2') }).first().scrollIntoViewIfNeeded();
      await page.screenshot({ path: testInfo.outputPath('service-guests.png'), animations: 'disabled' });

      const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR });
      await open(page, `/m/${token}/cancel`);
      await expect(page.getByTestId('confirm-cancel')).toBeVisible();
      await expect(page.getByTestId('reason')).toBeVisible();
      await noHorizontalScroll(page);
      await page.screenshot({ path: testInfo.outputPath('cancel.png'), fullPage: true, animations: 'disabled' });

      await open(page, `/m/${token}/data`);
      await page.getByTestId('ask-delete').click();
      await expect(page.getByTestId('send-request')).toBeVisible();
      await page.screenshot({ path: testInfo.outputPath('delete-request.png'), fullPage: true, animations: 'disabled' });
    });
  });
}
