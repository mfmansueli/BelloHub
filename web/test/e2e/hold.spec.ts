// No time pressure (WCAG 2.2.1 and 2.2.3, accessibility-excellence.md §2.5): the time she picks is held without a
// countdown, and one line on the time step says so. Eleven minutes later (past the five-minute hold and the ten
// minutes a code stretches it to), the booking still goes through when the time is free, or shows the next free times
// when someone took it, and her name, phone and e-mail are still filled in (3.3.7 Redundant Entry).

import { chooseService, chooseSlot, confirmFirstVisit, DEFAULTS, fillYou, verify } from './flows';
import { expect, test } from './support';

const ELEVEN_MINUTES = '11:00';

test.describe('a slow booking loses nothing (no countdown)', () => {
  test.skip(({ lowEnd }) => lowEnd, 'not a performance test');

  test('the time step says the time is kept, and shows no countdown', async ({ page, slugFor }) => {
    await chooseService(page, slugFor('maria'));
    await expect(page.locator('[data-testid^="slot-"]').first()).toBeVisible();
    await expect(page.getByTestId('hold-note')).toHaveText(/few minutes/);
    await expect(page.locator('main [role="timer"]')).toHaveCount(0);
  });

  test('eleven minutes later a time still free is booked', async ({ page, slugFor }) => {
    await page.clock.install();
    const slug = slugFor('maria');
    await chooseService(page, slug);
    await chooseSlot(page);
    await fillYou(page);
    await expect(page.getByTestId('code')).toBeVisible();
    await page.clock.fastForward(ELEVEN_MINUTES);
    await verify(page);
    await confirmFirstVisit(page);
    await expect(page.getByTestId('booking-card')).toBeVisible();
  });

  test('eleven minutes later a time someone took shows the next ones, and her details are still there', async ({ page, mock, slugFor }) => {
    await page.clock.install();
    const slug = slugFor('maria');
    await chooseService(page, slug);
    const chosen = await chooseSlot(page);
    await fillYou(page);
    await expect(page.getByTestId('code')).toBeVisible();
    await page.clock.fastForward(ELEVEN_MINUTES);
    // Meanwhile another client books exactly that time.
    await mock.seed({ slug, startsInMinutes: (Date.parse(chosen) - Date.now()) / 60_000, serviceId: 'brazilian', name: 'Someone Else', phone: '+5511900000123' });
    await verify(page);
    await confirmFirstVisit(page);

    await expect(page.getByTestId('slot-taken')).toBeVisible();
    const suggestion = page.locator('[data-testid^="suggest-"]').first();
    await expect(suggestion).toBeVisible();
    await suggestion.click();
    await page.getByTestId('continue').click();
    await expect(page.getByTestId('name')).toHaveValue(DEFAULTS.name);
    await expect(page.getByTestId('email')).toHaveValue(DEFAULTS.email);
    await expect(page.getByTestId('phone')).not.toHaveValue('');
  });
});
