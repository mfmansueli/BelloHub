// D119 (WEB-2): Bk-1's header leads with the business name when she has one, her name under it; without one her name
// is the title alone; long names wrap inside the column. The footer's brand mark is the app icon's "b" with no tile,
// in the page's tokens (never the black square an unset fill used to draw). On the mist (D164) the mark's front is the
// accent of text: the action's orange is 2.9:1 where the clouds meet in light.

import { expect, open, test } from './support';

test('the business name is the title and her name the line under it', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria')}`);
  await expect(page.locator('h1#page-title')).toHaveText('Studio Maria');
  await expect(page.getByTestId('hero-subtitle')).toHaveText('Maria Beauty');
  await expect(page).toHaveTitle('Studio Maria · Maria Beauty · Bello Hub');
});

test('without a business name her name is the title alone', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria-solo')}`);
  await expect(page.locator('h1#page-title')).toHaveText('Maria Beauty');
  await expect(page.getByTestId('hero-subtitle')).toHaveCount(0);
  await expect(page).toHaveTitle('Maria Beauty · Bello Hub');
});

for (const locale of ['de', 'ar'] as const) {
  test.describe(locale, () => {
    test.use({ locale, viewport: { width: 320, height: 640 } });

    test(`long names wrap inside the column (${locale})`, async ({ page, slugFor }) => {
      await open(page, `/${slugFor('maria-long')}`);
      for (const selector of ['h1#page-title', '[data-testid="hero-subtitle"]']) {
        const fits = await page.locator(selector).evaluate((element) => element.scrollWidth <= element.clientWidth + 1);
        expect(fits, selector).toBe(true);
      }
      expect(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth)).toBe(true);
    });
  });
}

for (const scheme of ['light', 'dark'] as const) {
  test.describe(scheme, () => {
    test.use({ colorScheme: scheme });

    test(`the footer mark has no tile and takes the page's tokens (${scheme})`, async ({ page, mock, slugFor }) => {
      const slug = slugFor('maria');
      const { token } = await mock.seed({ slug, startsInMinutes: 50 * 60 });
      for (const place of [{ path: `/${slug}`, front: '--rose-text' }, { path: `/m/${token}`, front: '--action' }]) {
        await open(page, place.path);
        const mark = page.locator('.by .brand-mark');
        await expect(mark).toBeVisible();
        await expect(mark.locator('rect')).toHaveCount(0);
        const fills = await mark.evaluate((svg, frontToken) => {
          const root = getComputedStyle(document.documentElement);
          const probe = (variable: string): string => {
            const element = document.createElement('i');
            element.style.color = root.getPropertyValue(variable);
            document.body.append(element);
            const value = getComputedStyle(element).color;
            element.remove();
            return value;
          };
          const front = svg.querySelector('.bm-front');
          const relief = svg.querySelector('.bm-relief');
          return {
            front: front === null ? '' : getComputedStyle(front).fill,
            relief: relief === null ? '' : getComputedStyle(relief).fill,
            frontToken: probe(frontToken),
            sage: probe('--sage'),
          };
        }, place.front);
        expect(fills.front, place.path).toBe(fills.frontToken);
        expect(fills.relief, place.path).toBe(fills.sage);
        expect(fills.front, place.path).not.toBe('rgb(0, 0, 0)');
      }
    });
  });
}
