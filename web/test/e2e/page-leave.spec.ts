// A request that would start while the page is being left is never an uncaught error (the guard of support.ts).
// WebKit refuses every request from the moment of leaving until the next page arrives; here that moment is made long:
// the next page is slow, and she taps "Try again" on the page she is leaving.

import { expect, open, ready, test } from './support';

test.skip(({ lowEnd }) => lowEnd, 'not a performance test');

test('asking again while the next page is on its way: nothing is sent, no error, and the next page opens', async ({ page, mock, guard, slugFor }) => {
  const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 50 * 60 });
  await page.route('**/api/getBooking', (route) => route.fulfill({ status: 500, json: {} }), { times: 1 });
  await open(page, `/m/${token}`);
  await expect(page.getByTestId('load-failed')).toBeVisible();
  const reads = () => guard.requests.filter((request) => request.url.endsWith('/api/getBooking')).length;
  expect(reads()).toBe(1);
  // From timers: while the next page is on its way Playwright answers no question about this one.
  await page.evaluate(() => {
    setTimeout(() => { window.location.href = '/__test/slow-page'; }, 0);
    setTimeout(() => { document.querySelector<HTMLElement>('[data-testid="load-failed"] button')?.click(); }, 300);
  });
  await page.waitForURL('**/privacy');
  await ready(page);
  expect(reads()).toBe(1);
});
