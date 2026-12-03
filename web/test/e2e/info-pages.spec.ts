// Bello Hub's own pages (wave 5 AX-S, D95, D96): /help (the App Store support URL), /terms, /accessibility and the
// old /legal/* addresses. Each one loads in English and Arabic, passes axe (WCAG 2.2 AA, zero violations), gives the
// support address, and leads to the others.

import AxeBuilder from '@axe-core/playwright';
import type { Page } from '@playwright/test';

import { expect, noHorizontalScroll, open, test } from './support';

async function scan(page: Page, label: string): Promise<void> {
  const results = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice']).analyze();
  const found = results.violations.map((violation) => `${violation.id}: ${violation.help} (${violation.nodes.map((node) => node.target.join(' ')).slice(0, 3).join(', ')})`);
  expect(found, `axe on ${label}`).toEqual([]);
}

for (const locale of ['en-US', 'ar'] as const) {
  test.describe(`the info pages (${locale})`, () => {
    test.use({ locale, reducedMotion: 'reduce' });
    test.skip(({ lowEnd }) => lowEnd, 'not a performance test');

    test('help, terms and accessibility load with a heading and pass axe', async ({ page, browserName }) => {
      for (const path of ['/help', '/terms', '/accessibility']) {
        await open(page, path);
        await expect(page.getByTestId(`info-page-${path.slice(1)}`)).toBeVisible();
        await expect(page.getByRole('heading', { level: 1 }).first()).toBeVisible();
        await expect(page.getByTestId('info-links')).toBeVisible();
        if (browserName === 'chromium') await scan(page, path);
      }
      await expect(page.locator('html')).toHaveAttribute('dir', locale === 'ar' ? 'rtl' : 'ltr');
    });

    test('they fit a 320 px wide screen without horizontal scrolling (WCAG 1.4.10)', async ({ page }) => {
      await page.setViewportSize({ width: 320, height: 640 });
      for (const path of ['/help', '/terms', '/accessibility']) {
        await open(page, path);
        await noHorizontalScroll(page);
      }
    });
  });
}

test.describe('the info pages', () => {
  test.skip(({ lowEnd }) => lowEnd, 'not a performance test');

  test('help gives the support address as an e-mail link with only a subject', async ({ page }) => {
    await open(page, '/help');
    const write = page.getByTestId('help-write');
    const href = await write.getAttribute('href');
    expect(href).toMatch(/^mailto:[^?]+@[^?]+\?subject=/);
    expect(href).not.toContain('body=');
    for (const id of ['start', 'records', 'price', 'cancel', 'delete']) await expect(page.getByTestId(`help-question-${id}`)).toBeVisible();
  });

  test('the license texts are a page of their own, linked from the others, in English and left to right', async ({ page, browserName }) => {
    // The page fades in: axe would measure the colours halfway.
    await page.emulateMedia({ reducedMotion: 'reduce' });
    await open(page, '/help');
    await page.getByTestId('info-link-licenses').click();
    await expect(page).toHaveURL(/\/legal\/licenses$/);
    const text = page.getByTestId('license-text');
    await expect(text).toContainText('libphonenumber-js');
    await expect(text).toContainText('Apache License');
    await expect(text).toHaveAttribute('dir', 'ltr');
    if (browserName === 'chromium') await scan(page, 'licenses');
    await page.setViewportSize({ width: 320, height: 640 });
    await noHorizontalScroll(page);
  });

  test('the accessibility statement gives the same address to report a barrier', async ({ page }) => {
    await open(page, '/help');
    const href = (await page.getByTestId('help-write').getAttribute('href')) ?? '';
    const email = href.slice('mailto:'.length, href.indexOf('?'));
    await open(page, '/accessibility');
    await expect(page.getByTestId('info-page-accessibility')).toContainText(email);
  });

  test('the store drafts\' old addresses open the terms and the privacy policy', async ({ page }) => {
    await open(page, '/legal/terms');
    await expect(page.getByTestId('info-page-terms')).toBeVisible();
    await open(page, '/legal/privacy');
    await expect(page.getByTestId('info-page-privacy')).toBeVisible();
  });

  test('every page leads to the others, and the landing page to all of them', async ({ page }) => {
    await open(page, '/');
    for (const target of ['help', 'privacy', 'terms', 'accessibility']) await expect(page.getByTestId(`info-link-${target}`)).toBeVisible();
    await page.getByTestId('info-link-help').click();
    await expect(page.getByTestId('info-page-help')).toBeVisible();
    await expect(page.getByTestId('info-link-help')).toHaveCount(0);
    await page.getByTestId('info-link-accessibility').click();
    await expect(page).toHaveURL(/\/accessibility$/);
    await expect(page.getByTestId('info-page-accessibility')).toBeVisible();
    await page.getByTestId('info-link-terms').click();
    await expect(page).toHaveURL(/\/terms$/);
    await expect(page.getByTestId('info-page-terms')).toBeVisible();
  });

  test('an English page has no Impressum link, and /impressum still shows the German text marked as German', async ({ page }) => {
    await open(page, '/');
    await expect(page.getByTestId('info-link-impressum')).toHaveCount(0);
    await expect(page.getByTestId('footer-impressum')).toHaveCount(0);
    await open(page, '/impressum');
    await expect(page.getByTestId('info-page-impressum')).toContainText('Impressum');
    await expect(page.getByTestId('info-page-impressum').locator('[lang="de"]')).toHaveCount(1);
  });
});

test.describe('the Impressum (de, D105)', () => {
  test.use({ locale: 'de-DE', reducedMotion: 'reduce' });
  test.skip(({ lowEnd }) => lowEnd, 'not a performance test');

  test('every German page reaches it from the footer, and it names the operator\'s postal address', async ({ page, browserName }) => {
    await open(page, '/');
    await expect(page.getByTestId('info-link-impressum')).toBeVisible();
    await page.getByTestId('footer-impressum').click();
    await expect(page).toHaveURL(/\/impressum$/);
    const text = page.getByTestId('info-page-impressum');
    await expect(text).toContainText('Via Venasca 25, 10139 Torino (TO), Italia');
    await expect(text.locator('[lang]')).toHaveCount(0);
    await expect(page.getByTestId('info-link-impressum')).toHaveCount(0);
    if (browserName === 'chromium') await scan(page, '/impressum');
  });
});
