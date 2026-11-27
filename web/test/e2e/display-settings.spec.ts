// The web page under the display settings beyond AA (accessibility-excellence.md §2.3 and §2.7): Windows contrast
// themes (forced colours) and Reduce Transparency. Chromium only: it is the engine that emulates both (forced colours
// through Playwright, Reduce Transparency through the DevTools protocol), and the CSS is the same in every engine.

import AxeBuilder from '@axe-core/playwright';
import type { Locator, Page } from '@playwright/test';

import { chooseService } from './flows';
import { expect, open, test } from './support';

/** The painted state of a control, as the contrast theme leaves it. */
async function paint(locator: Locator): Promise<{ background: string; color: string; outline: string; border: string }> {
  return locator.evaluate((element) => {
    const style = getComputedStyle(element);
    return { background: style.backgroundColor, color: style.color, outline: `${style.outlineStyle} ${style.outlineWidth}`, border: style.borderTopColor };
  });
}

async function expectChosenStandsOut(chosen: Locator, other: Locator, what: string): Promise<void> {
  const [picked, plain] = await Promise.all([paint(chosen), paint(other)]);
  expect(picked.background, `${what}: the chosen one is filled differently`).not.toBe(plain.background);
  expect(picked.color, `${what}: and its text changes with it`).not.toBe(plain.color);
  expect(picked.outline, `${what}: and it has an outline`).toMatch(/^solid [2-9]/);
}

async function axe(page: Page, label: string): Promise<void> {
  const results = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa']).analyze();
  expect(results.violations.map((violation) => `${violation.id}: ${violation.nodes.map((node) => node.target.join(' ')).join(', ')}`), `axe on ${label}`).toEqual([]);
}

test.describe('forced colours and Reduce Transparency', () => {
  test.skip(({ browserName }) => browserName !== 'chromium', 'Chromium emulates both settings');
  test.skip(({ lowEnd }) => lowEnd, 'not a performance test');
  test.use({ reducedMotion: 'reduce' });

  test('in a contrast theme the chosen service, day and time keep a visible state, and axe still passes', async ({ page, slugFor }) => {
    await page.emulateMedia({ forcedColors: 'active' });
    const slug = slugFor('maria');
    await open(page, `/${slug}`);
    expect(await page.evaluate(() => matchMedia('(forced-colors: active)').matches)).toBe(true);
    await axe(page, 'Bk-1 in forced colours');

    await chooseService(page, slug);
    const slots = page.locator('[data-testid^="slot-"]:not([aria-disabled="true"])');
    await expect(slots.nth(1)).toBeVisible();
    await slots.first().click();
    await expect(slots.first()).toHaveAttribute('aria-pressed', 'true');
    await expectChosenStandsOut(slots.first(), slots.nth(1), 'time');

    const chosenDay = page.locator('[role="gridcell"][aria-selected="true"] > .cal-day');
    const otherDay = page.locator('[role="gridcell"]:not([aria-selected="true"]) > .cal-day:not([aria-disabled="true"])').first();
    await expect(chosenDay).toBeVisible();
    await expectChosenStandsOut(chosenDay, otherDay, 'day');
    // R2-01: axe's target-size rule reads a time that the sticky Continue bar covers at this scroll position as too
    // small, and how many times fall under the bar depends on the hour the test runs. In a viewport tall enough for
    // the whole page nothing is under the bar, and the rule still measures every target.
    const viewport = page.viewportSize();
    if (viewport) {
      const pageHeight = await page.evaluate(() => document.documentElement.scrollHeight);
      await page.setViewportSize({ width: viewport.width, height: Math.max(viewport.height, pageHeight + 200) });
    }
    await axe(page, 'Bk-4 in forced colours');
    if (viewport) await page.setViewportSize(viewport);

    await page.getByTestId('back').click();
    const options = page.locator('.option');
    await expect(options.nth(1)).toBeVisible();
    const chosenOption = page.locator('.option:has(input:checked)').first();
    await expect(chosenOption).toBeVisible();
    await expectChosenStandsOut(chosenOption, page.locator('.option:not(:has(input:checked))').first(), 'service');
  });

  test('with Reduce Transparency a sheet covers the page with a plain scrim, no blur', async ({ page, slugFor }) => {
    const session = await page.context().newCDPSession(page);
    const backdrop = async (): Promise<{ filter: string; background: string }> =>
      page.getByTestId('lang-sheet').evaluate((dialog) => {
        const style = getComputedStyle(dialog, '::backdrop');
        return { filter: style.backdropFilter, background: style.backgroundColor };
      });
    await open(page, `/${slugFor('maria')}`);
    await page.getByTestId('lang-open').click();
    await expect(page.getByTestId('lang-sheet')).toBeVisible();
    const usual = await backdrop();
    expect(usual.filter).toContain('blur');
    await page.keyboard.press('Escape');

    await session.send('Emulation.setEmulatedMedia', { features: [{ name: 'prefers-reduced-transparency', value: 'reduce' }] });
    expect(await page.evaluate(() => matchMedia('(prefers-reduced-transparency: reduce)').matches)).toBe(true);
    await page.getByTestId('lang-open').click();
    await expect(page.getByTestId('lang-sheet')).toBeVisible();
    const reduced = await backdrop();
    expect(reduced.filter).toBe('none');
    expect(reduced.background).not.toBe(usual.background);
  });
});
