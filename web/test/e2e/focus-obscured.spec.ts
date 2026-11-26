// WCAG 2.4.11 Focus Not Obscured (accessibility-excellence.md §2.6): Tab through the pages that have the sticky action
// bar, on a short screen, and the focused control is never under the bar. Chromium only: Playwright's WebKit moves
// focus on Tab without scrolling the page at all (measured 2026-11-26: the fourth field sat at 609 px in a 560 px
// viewport with scrollY 0), so it cannot show what the bar covers; iPhone Safari is checked by hand in H23 item 11.
// Without the root's scroll padding this test fails on Bk-5 (the e-mail field lands under the bar).

import type { Page } from '@playwright/test';

import { chooseService, chooseSlot } from './flows';
import { expect, open, test } from './support';

const HOUR = 60;

interface Focused {
  readonly name: string;
  readonly hidden: boolean;
}

/** Presses Tab `steps` times and lists every control (outside the bar and any sheet) whose box meets the bar's. */
async function walk(page: Page, label: string, steps = 40): Promise<string[]> {
  const covered: string[] = [];
  let reached = 0;
  for (let step = 0; step < steps; step += 1) {
    await page.keyboard.press('Tab');
    const focused = await page.evaluate((): Focused | null => {
      const element = document.activeElement;
      const bar = document.querySelector('.bar');
      if (!(element instanceof HTMLElement) || element === document.body || bar === null) return null;
      if (bar.contains(element) || element.closest('dialog') !== null || element.closest('header') !== null) return null;
      const box = element.getBoundingClientRect();
      const barBox = bar.getBoundingClientRect();
      const hidden = box.height > 0 && box.bottom > barBox.top + 0.5 && box.top < barBox.bottom - 0.5;
      return { name: element.dataset['testid'] ?? element.id ?? element.tagName, hidden };
    });
    if (focused === null) continue;
    reached += 1;
    if (focused.hidden) covered.push(`${label}: ${focused.name}`);
  }
  expect(reached, `${label}: Tab reached controls in the page`).toBeGreaterThan(0);
  return covered;
}

test.describe('focus is never under the action bar', () => {
  test.skip(({ lowEnd }) => lowEnd, 'not a performance test');
  test.skip(({ browserName }) => browserName !== 'chromium', "Playwright's WebKit does not scroll a field into view on Tab");
  test.use({ viewport: { width: 360, height: 560 }, reducedMotion: 'reduce' });

  test('the service list, the details form and the health form', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const covered: string[] = [];

    await open(page, `/${slug}`);
    await page.getByTestId('service-brazilian').click();
    await expect(page.getByTestId('continue')).toBeVisible();
    covered.push(...(await walk(page, 'Bk-2 services')));

    await chooseService(page, slug);
    await chooseSlot(page);
    await expect(page.getByTestId('name')).toBeVisible();
    covered.push(...(await walk(page, 'Bk-5 details', 20)));

    const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR });
    await open(page, `/m/${token}/form`);
    await expect(page.getByTestId('submit-intake')).toBeVisible();
    covered.push(...(await walk(page, 'Cl-4 health form', 60)));

    expect(covered, 'focused controls covered by the sticky bar').toEqual([]);
  });
});
