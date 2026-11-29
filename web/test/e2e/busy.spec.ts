// WEB-2 (owner, 2026-11-29: "Send verification code" did nothing visible for seconds): every action that waits on the
// server shows the shared busy state from the tap itself, keeps it until the next step or an error shows, ignores a
// second tap, and past a second says "Loading…" to a screen reader. Each test holds the request with a route until it
// has looked.

import type { Page, Route } from '@playwright/test';

import { expect, open, test } from './support';
import { chooseService, chooseSlot, fillYou, verify } from './flows';

const HOUR = 60;

/** Holds every request to one function until `release` is called; counts them. */
async function hold(page: Page, name: string): Promise<{ release: () => void; count: () => number }> {
  let open = false;
  let calls = 0;
  const waiting: Route[] = [];
  await page.route(`**/api/${name}`, async (route) => {
    calls += 1;
    if (open) await route.continue();
    else waiting.push(route);
  });
  return {
    release: () => {
      open = true;
      for (const route of waiting.splice(0)) void route.continue();
    },
    count: () => calls,
  };
}

test('"Send verification code" is busy from the tap until the code step opens, and sends one e-mail @core', async ({ page, slugFor }) => {
  await chooseService(page, slugFor('maria'));
  await chooseSlot(page);
  const held = await hold(page, 'sendEmailCode');
  await fillYou(page);
  const button = page.getByTestId('send-code');
  await expect(button).toHaveAttribute('aria-busy', 'true');
  await expect(button.locator('.spinner')).toBeVisible();
  await button.click({ force: true });
  await button.press('Enter');
  // Past a second the wait is said, still on Bk-5.
  await expect(page.getByTestId('send-code-waiting')).toHaveText(/Loading/);
  await expect(page).toHaveURL(/\/you$/);
  held.release();
  await expect(page).toHaveURL(/\/verify$/);
  await expect(page.getByTestId('via')).not.toHaveText(/Sending/);
  expect(held.count()).toBe(1);
});

test('Bk-6 shows the error of a first code that could not be sent, with its way out', async ({ page, slugFor }) => {
  await chooseService(page, slugFor('maria'));
  await chooseSlot(page);
  await page.route('**/api/sendEmailCode', (route) => route.fulfill({ status: 503, contentType: 'application/json', body: JSON.stringify({ error: { status: 'UNAVAILABLE', message: 'UNAVAILABLE' } }) }));
  await fillYou(page);
  await expect(page).toHaveURL(/\/verify$/);
  await expect(page.getByTestId('change-email')).toBeVisible();
  await expect(page.locator('.notice')).toBeVisible();
});

test('"Confirm" is busy while the booking is made, and "Skip" waits with it @core', async ({ page, slugFor }) => {
  await chooseService(page, slugFor('maria'));
  await chooseSlot(page);
  await fillYou(page);
  await verify(page);
  const held = await hold(page, 'createBooking');
  await page.getByTestId('confirm').click();
  await expect(page.getByTestId('confirm')).toHaveAttribute('aria-busy', 'true');
  await expect(page.getByTestId('skip')).toHaveAttribute('aria-disabled', 'true');
  await page.getByTestId('skip').click({ force: true });
  held.release();
  await expect(page.getByTestId('booking-card')).toBeVisible();
  expect(held.count()).toBe(1);
});

test('"Cancel appointment" is busy while the server cancels', async ({ page, mock, slugFor }) => {
  const slug = slugFor('maria');
  const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR });
  await open(page, `/m/${token}/cancel`);
  const held = await hold(page, 'cancelBooking');
  await page.getByTestId('confirm-cancel').click();
  await expect(page.getByTestId('confirm-cancel')).toHaveAttribute('aria-busy', 'true');
  await page.getByTestId('confirm-cancel').click({ force: true });
  held.release();
  await expect.poll(async () => (await mock.bookings(slug))[0]?.status).toBe('cancelledByClient');
  expect(held.count()).toBe(1);
});

test('a running-late chip shows its own spinner and keeps focus while the report is on its way', async ({ page, mock, slugFor }) => {
  const slug = slugFor('maria');
  const { token } = await mock.seed({ slug, startsInMinutes: 1 * HOUR });
  await open(page, `/m/${token}`);
  const held = await hold(page, 'reportLate');
  // From the keyboard (Safari never focuses a clicked button): the chip must keep the focus while it waits.
  await page.getByTestId('late-15').focus();
  await page.keyboard.press('Enter');
  await expect(page.getByTestId('late-15')).toHaveAttribute('aria-busy', 'true');
  await expect(page.getByTestId('late-15').locator('.spinner')).toBeVisible();
  await expect(page.getByTestId('late-15')).toBeFocused();
  await expect(page.getByTestId('late-10')).toHaveAttribute('aria-disabled', 'true');
  held.release();
  await expect(page.getByTestId('late-15')).toHaveAttribute('aria-pressed', 'true');
  await expect(page.getByTestId('late-15')).not.toHaveAttribute('aria-busy', 'true');
});

test('"Send code" on Find my appointment is busy until the code step opens', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria')}/find`);
  const held = await hold(page, 'sendEmailCode');
  await page.getByTestId('email').fill('helena@example.com');
  await page.getByTestId('send-code').click();
  await expect(page.getByTestId('send-code')).toHaveAttribute('aria-busy', 'true');
  held.release();
  await expect(page.getByTestId('code')).toBeVisible();
  expect(held.count()).toBe(1);
});
