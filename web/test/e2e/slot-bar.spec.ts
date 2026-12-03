// The time buttons and the action bar (Bk-4, Cl-9 reschedule, Cl-3 rebook): the bar never hides or cuts the times.
// Measured at many screen heights, because which row the bar would cut depends on the height, the text and the month.

import AxeBuilder from '@axe-core/playwright';
import type { Page } from '@playwright/test';

import { chooseService } from './flows';
import { expect, open, test, type Mock } from './support';

const HOUR = 60;
const HEIGHTS = [560, 667, 700, 740, 812, 839, 870, 932];

const PAGES: Readonly<Record<string, (page: Page, mock: Mock, slug: string) => Promise<void>>> = {
  'Bk-4 time': async (page, _mock, slug) => {
    await chooseService(page, slug);
  },
  'Cl-9 reschedule': async (page, mock, slug) => {
    const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR });
    await open(page, `/m/${token}/reschedule`);
  },
  'Cl-3 rebook': async (page, mock, slug) => {
    await open(page, `/p/${await mock.seedPortal(slug)}`);
    const { token } = await mock.seed({ slug, startsInMinutes: -24 * HOUR, status: 'completed', phone: '+5511900000777' });
    await open(page, `/m/${token}/rebook`);
  },
};

const slots = (page: Page) => page.locator('[data-testid^="slot-2"]');

/** The times that meet the bar on the screen: wholly or partly under it, or only the ones it cuts in two. */
async function underBar(page: Page, only: 'any' | 'cut'): Promise<string[]> {
  return page.evaluate((mode) => {
    const bar = document.querySelector('.bar')?.getBoundingClientRect();
    if (bar === undefined) return ['no bar'];
    return [...document.querySelectorAll<HTMLElement>('.slot')].flatMap((slot) => {
      const box = slot.getBoundingClientRect();
      const meets = box.bottom > bar.top + 0.5 && box.top < bar.bottom - 0.5;
      const cut = meets && box.top < bar.top - 0.5;
      return (mode === 'any' ? meets && bar.top < window.innerHeight : cut) ? [slot.dataset['testid'] ?? ''] : [];
    });
  }, only);
}

async function scan(page: Page): Promise<string[]> {
  const results = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice']).analyze();
  return results.violations.map((violation) => `${violation.id}: ${violation.nodes.map((node) => node.target.join(' ')).join(', ')}`);
}

for (const locale of ['en-US', 'ar'] as const) {
  test.describe(`the times and the bar (${locale})`, () => {
    test.use({ locale, reducedMotion: 'reduce' });
    test.skip(({ lowEnd }) => lowEnd, 'not a performance test');

    for (const [name, arrive] of Object.entries(PAGES)) {
      test(`${name}: nothing covers the times before a choice, and no time is cut after it`, async ({ page, mock, slugFor, browserName }) => {
        test.slow();
        const size = page.viewportSize() ?? { width: 390, height: 844 };
        await arrive(page, mock, slugFor('maria'));
        await expect(slots(page).first()).toBeVisible();
        for (const height of HEIGHTS) {
          await page.setViewportSize({ width: size.width, height });
          await page.evaluate(() => { window.scrollTo(0, 0); });
          expect(await underBar(page, 'any'), `${name} at ${String(height)}, before`).toEqual([]);
          // A choice with the bar over any part of the list: each one settles with no row cut.
          const count = await slots(page).count();
          for (const index of [0, Math.floor(count / 2), count - 1]) {
            await slots(page).nth(index).click();
            await expect(slots(page).nth(index)).toHaveAttribute('aria-pressed', 'true');
            expect(await underBar(page, 'cut'), `${name} at ${String(height)}, time ${String(index)}`).toEqual([]);
            const bar = await page.locator('.bar').boundingBox();
            expect((bar?.y ?? 0) + (bar?.height ?? 0), 'the bar is on the screen').toBeLessThanOrEqual(height + 1);
          }
          // Another day empties the choice, so the bar goes back to the end of the page.
          await page.locator('[role="gridcell"]:not([aria-selected]) .cal-day[data-state="free"]').first().click();
          await expect(page.locator('.bar')).toHaveClass(/bar-waiting/);
          await expect(slots(page).first()).toBeVisible();
        }
        if (browserName === 'chromium') {
          await page.evaluate(() => { window.scrollTo(0, 0); });
          expect(await scan(page), `axe on ${name}`).toEqual([]);
          await slots(page).first().click();
          expect(await scan(page), `axe on ${name}, time chosen`).toEqual([]);
        }
      });
    }

    test('the waiting list and its offer have no time under a bar', async ({ page, mock, slugFor, browserName }) => {
      const slug = slugFor('maria');
      await chooseService(page, slug);
      await page.getByTestId('waitlist-open').click();
      await expect(page.getByTestId('waitlist-sheet')).toBeVisible();
      if (browserName === 'chromium') expect(await scan(page), 'axe on the waiting list').toEqual([]);
      await page.keyboard.press('Escape');
      const { holdKey } = await mock.seedOffer(slug);
      await open(page, `/${slug}/time?offer=${holdKey}`);
      await expect(page.locator('.slot')).toHaveCount(0);
      if (browserName === 'chromium') expect(await scan(page), 'axe on the offer').toEqual([]);
    });
  });
}
