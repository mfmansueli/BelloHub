// D182 to D184 and D190 on the booking page: services in blocks by category, options inside a service, packages, and
// add-ons that show only with some services. The pages come from the mock's maria-blocks1, -blocks2 and -blocks4.

import AxeBuilder from '@axe-core/playwright';
import type { Page } from '@playwright/test';

import { LOCALE_IDS } from '../../src/lib/locales';
import { chooseSlot, confirmFirstVisit, fillYou, verify } from './flows';
import { expect, mainText, noHorizontalScroll, open, test } from './support';

const LEAK = /\b(?:bk|cl|common|price)\d*\.[A-Za-z][A-Za-z0-9.]*\b|\{\w+\}/;

async function axe(page: Page, label: string): Promise<void> {
  const results = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice']).analyze();
  expect(results.violations.map((violation) => `${violation.id}: ${violation.nodes.map((node) => node.target.join(' ')).join(', ')}`), label).toEqual([]);
}

/** From her page to the choice screen, without picking a service. */
async function openChoice(page: Page, slug: string): Promise<void> {
  await open(page, `/${slug}`);
  await page.getByTestId('book').click();
  await expect(page.getByTestId('continue')).toBeVisible();
}

test.describe('services by category on her page (D182)', () => {
  test('one category: one list, no titles', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria-blocks1')}`);
    await expect(page.getByTestId('service-drain')).toBeVisible();
    await expect(page.getByTestId('service-laser')).toBeVisible();
    await expect(page.locator('[data-testid^="block-"]')).toHaveCount(0);
    await expect(page.getByTestId('categories')).toHaveCount(0);
    // A service with two options says both under its name.
    await expect(page.getByTestId('service-drain')).toContainText('60 min or 90 min');
  });

  test('two categories: both titled, in her order, every service in view', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria-blocks2')}`);
    const titles = page.locator('[data-testid^="block-"] h3');
    await expect(titles).toHaveText(['Hair removal', 'Face']);
    for (const id of ['laser', 'skin', 'hydra', 'micro']) await expect(page.getByTestId(`service-${id}`)).toBeVisible();
    await expect(page.getByTestId('categories')).toHaveCount(0);
  });

  test('four blocks: one row per category, with its count and lowest price; packages last @core', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria-blocks4')}`);
    const rows = page.getByTestId('categories').locator('li');
    await expect(rows).toHaveCount(4);
    await expect(rows.nth(0)).toContainText('Face');
    await expect(rows.nth(0)).toContainText('5 services');
    await expect(rows.nth(0)).toContainText('From R$');
    await expect(rows.nth(3)).toContainText('Packages');
    await expect(rows.nth(3)).toContainText('3 packages');
    await expect(page.getByTestId('service-skin')).toHaveCount(0);
    await noHorizontalScroll(page);
  });

  test('tapping a category opens the choice screen at it, fully open', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria-blocks4')}`);
    await page.getByTestId('category-face').click();
    const face = page.getByTestId('block-face');
    await expect(face.locator('input[name="service"]')).toHaveCount(5);
    await expect(page.getByTestId('see-more-face')).toHaveCount(0);
    // The other blocks stay closed: 2 of Body (no "See more"), 1 of Hair removal, 3 packages.
    await expect(page.getByTestId('block-body').locator('input[name="service"]')).toHaveCount(2);
  });

  test('a closed block shows 3 services and "See more" opens the rest in place', async ({ page, slugFor }) => {
    await openChoice(page, slugFor('maria-blocks4'));
    const face = page.getByTestId('block-face');
    await expect(face.locator('input[name="service"]')).toHaveCount(3);
    const more = page.getByTestId('see-more-face');
    await expect(more).toHaveText('See 2 more in Face');
    await more.click();
    await expect(face.locator('input[name="service"]')).toHaveCount(5);
    await expect(more).toHaveCount(0);
    // Each block is a group named by its title.
    await expect(page.getByRole('group', { name: 'Face' })).toBeVisible();
  });
});

test.describe('options inside a service (D183)', () => {
  test('several areas add up their time and price, and the booking carries them @core', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria-blocks4');
    await openChoice(page, slug);
    await page.getByTestId('option-laser').check();
    const options = page.getByTestId('options-laser');
    await expect(options).toBeVisible();
    await expect(options.locator('legend')).toHaveText('Choose one or more');
    await page.getByTestId('service-option-underarm').check();
    await page.getByTestId('service-option-lip').check();
    await expect(page.getByTestId('summary')).toContainText('Laser hair removal: Underarm + Upper lip');
    await expect(page.getByTestId('summary')).toContainText('25 min');
    await expect(page.getByTestId('summary')).toContainText('100');
    await page.getByTestId('continue').click();
    await chooseSlot(page);
    await fillYou(page);
    await verify(page);
    await confirmFirstVisit(page);
    await expect(page.getByTestId('booking-card')).toContainText('Laser hair removal: Underarm + Upper lip');
    const [booking] = await mock.bookings(slug);
    expect(booking).toMatchObject({ serviceId: 'laser', optionIds: ['underarm', 'lip'], durationMinutes: 25 });
  });

  test('a length is one choice: the second replaces the first', async ({ page, slugFor }) => {
    await openChoice(page, slugFor('maria-blocks4'));
    await page.getByTestId('option-drain').check();
    await expect(page.getByTestId('options-drain').locator('legend')).toHaveText('Choose one');
    await page.getByTestId('service-option-d60').check();
    await page.getByTestId('service-option-d90').check();
    await expect(page.getByTestId('service-option-d60')).not.toBeChecked();
    await expect(page.getByTestId('summary')).toContainText('Lymphatic drainage: 90 min');
  });

  test('continue asks for an option first', async ({ page, slugFor }) => {
    await openChoice(page, slugFor('maria-blocks4'));
    await page.getByTestId('option-laser').check();
    await page.getByTestId('continue').click();
    await expect(page.getByTestId('option-missing')).toHaveText('Choose an option first.');
    await expect(page).toHaveURL(/\/service$/);
  });

  test('the search finds a service by the name of an option', async ({ page, slugFor }) => {
    await openChoice(page, slugFor('maria-blocks4'));
    await page.getByTestId('service-search').fill('upper lip');
    await expect(page.locator('input[name="service"]')).toHaveCount(1);
    await expect(page.getByTestId('option-laser')).toBeVisible();
  });

  test('a saved draft whose option was removed goes back to the choice', async ({ page, slugFor }) => {
    const slug = slugFor('maria-blocks4');
    await open(page, `/${slug}`);
    await page.evaluate((key) => {
      window.sessionStorage.setItem(key, JSON.stringify({ v: 1, draft: { slug: key.slice('bh.draft.'.length), serviceId: 'laser', optionIds: ['gone'], addOnIds: [], guests: 0, holdKey: 'k'.repeat(24), idempotencyKey: crypto.randomUUID() } }));
    }, `bh.draft.${slug}`);
    await page.goto(`/${slug}/time`);
    await expect(page).toHaveURL(/\/service$/);
    await expect(page.getByTestId('options-laser')).toBeVisible();
    await expect(page.getByTestId('service-option-underarm')).not.toBeChecked();
  });
});

test.describe('packages (D184) and add-ons that show with some services (D190)', () => {
  test('a package shows its terms and price as she chose, and books its first session', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria-blocks4');
    await openChoice(page, slug);
    const block = page.getByTestId('block-_packages');
    await expect(block.getByRole('heading')).toHaveText('Packages');
    await expect(page.getByTestId('option-drain10').locator('xpath=..')).toContainText('10 sessions · once a week · 60 min each');
    await expect(page.getByTestId('option-laser6').locator('xpath=..')).toContainText('Price on request');
    await page.getByTestId('option-drain10').check();
    await expect(page.getByTestId('package-note')).toContainText('You book the first session now.');
    await expect(page.getByTestId('summary')).toContainText('Session 1 of 10');
    await page.getByTestId('continue').click();
    await chooseSlot(page);
    await fillYou(page);
    await verify(page);
    await confirmFirstVisit(page);
    const [booking] = await mock.bookings(slug);
    expect(booking).toMatchObject({ serviceId: 'drain10', durationMinutes: 60 });
  });

  test('only the add-ons that go with the chosen service are offered', async ({ page, slugFor }) => {
    await openChoice(page, slugFor('maria-blocks4'));
    // Before a service is picked: only the one that goes with every service.
    await expect(page.locator('[data-testid^="addon-"]')).toHaveCount(1);
    await page.getByTestId('option-skin').check();
    await expect(page.getByTestId('addon-mask')).toBeAttached();
    await expect(page.getByTestId('addon-gel')).toHaveCount(0);
    await page.getByTestId('option-laser').check();
    await expect(page.getByTestId('addon-gel')).toBeAttached();
    await expect(page.getByTestId('addon-mask')).toHaveCount(0);
    await expect(page.getByTestId('addon-tea')).toBeAttached();
  });
});

test.describe('accessibility and languages', () => {
  test.use({ reducedMotion: 'reduce' });

  test('axe finds nothing on the category home and on the choice with options open', async ({ page, slugFor, browserName }) => {
    test.skip(browserName !== 'chromium', 'axe runs on Chromium');
    const slug = slugFor('maria-blocks4');
    await open(page, `/${slug}`);
    await axe(page, 'category home');
    await page.getByTestId('book').click();
    await page.getByTestId('option-laser').check();
    await page.getByTestId('service-option-lip').check();
    await axe(page, 'choice with options');
  });

  test('every localization renders the blocks, options and packages with no leaked key', async ({ page, slugFor }) => {
    test.setTimeout(180_000);
    const slug = slugFor('maria-blocks4');
    expect(LOCALE_IDS).toHaveLength(14);
    for (const id of LOCALE_IDS) {
      await page.context().addInitScript((value) => { window.localStorage.setItem('bh.lang', value); }, id);
      await open(page, `/${slug}`);
      await expect(page.locator('html'), id).toHaveAttribute('lang', id);
      await expect(page.getByTestId('categories').locator('li'), id).toHaveCount(4);
      expect(await mainText(page), `${id} home`).not.toMatch(LEAK);
      await page.getByTestId('book').click();
      await page.getByTestId('option-laser').check();
      await page.getByTestId('option-drain10').check();
      expect(await mainText(page), `${id} choice`).not.toMatch(LEAK);
      await noHorizontalScroll(page);
    }
  });
});

test.describe('Arabic, right to left', () => {
  test.use({ locale: 'ar' });

  test('a category row puts its name at the start edge (right) and its price at the end edge (left)', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria-blocks4')}`);
    await expect(page.locator('html')).toHaveAttribute('dir', 'rtl');
    const row = page.getByTestId('category-face');
    const box = await row.boundingBox();
    const name = await row.locator('.grow').boundingBox();
    const price = await row.locator('.end').boundingBox();
    const middle = (box?.x ?? 0) + (box?.width ?? 0) / 2;
    expect((name?.x ?? 0) + (name?.width ?? 0) / 2).toBeGreaterThan(middle);
    expect((price?.x ?? 0) + (price?.width ?? 0) / 2).toBeLessThan(middle);
    await page.getByTestId('book').click();
    await page.getByTestId('option-laser').check();
    await expect(page.getByTestId('options-laser').locator('legend')).toHaveText('يرجى اختيار واحد أو أكثر');
    await noHorizontalScroll(page);
  });
});
