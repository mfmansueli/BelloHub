// Bk-4's month while the free times load (owner report 2026-11-25, real iPhone): the month opened all grey, like a month
// with no free time, until a cold getSlots answered (2.6 s on dev). Now a loading month says it is looking and its days
// stay neutral; the free days light up when the answer arrives; and the service step asks for that answer early, so
// Bk-4 usually has it at once.

import type { Page, Route } from '@playwright/test';

import { expect, open, test } from './support';

const GET_SLOTS = '**/getSlots';

/** Holds every getSlots request until `release` is called, then lets it through to the mock. */
async function holdSlots(page: Page): Promise<{ release: () => void; seen: () => number }> {
  let open = (): void => undefined;
  const gate = new Promise<void>((resolve) => {
    open = resolve;
  });
  let count = 0;
  await page.route(GET_SLOTS, async (route: Route) => {
    count += 1;
    await gate;
    await route.continue();
  });
  return { release: () => { open(); }, seen: () => count };
}

/** Days marked unavailable that are today or later (none may be while the month loads). */
async function closedFromToday(page: Page): Promise<string[]> {
  return page.evaluate(() => {
    const today = document.querySelector<HTMLElement>('button.cal-day.today')?.dataset['day'] ?? '';
    return [...document.querySelectorAll<HTMLElement>('button.cal-day[aria-disabled="true"]')]
      .map((day) => day.dataset['day'] ?? '')
      .filter((day) => day >= today);
  });
}

test.describe('Bk-4 month while the free times load', () => {
  test('says it is looking and shows no day as unavailable, then lights the free days up', async ({ page, slugFor }) => {
    const slots = await holdSlots(page);
    await open(page, `/${slugFor('maria')}`);
    await page.getByTestId('service-glow').click();
    await page.getByTestId('continue').click();

    const grid = page.getByRole('grid');
    await expect(page.getByTestId('cal-loading')).toHaveText('Looking for free times…');
    await expect(page.getByRole('status').filter({ hasText: 'Looking for free times…' })).toBeVisible();
    await expect(grid).toHaveAttribute('aria-busy', 'true');
    const pending = page.locator('button.cal-day[data-state="pending"]');
    await expect(pending.first()).toBeVisible();
    expect(await closedFromToday(page)).toEqual([]);
    expect(await page.locator('button.cal-day[data-state="free"]').count()).toBe(0);
    // Full strength, not the dim look of a closed day.
    expect(await pending.first().evaluate((day) => getComputedStyle(day).opacity)).toBe('1');
    expect(await pending.first().getAttribute('aria-label')).not.toMatch(/unavailable/);

    slots.release();
    await expect(page.locator('button.cal-day[data-state="free"]').first()).toBeVisible();
    await expect(page.locator('button.cal-day[data-state="pending"]')).toHaveCount(0);
    await expect(grid).not.toHaveAttribute('aria-busy', 'true');
    await expect(page.getByTestId('cal-loading')).toHaveText('');
    await expect(page.locator('[data-testid^="slot-"]').first()).toBeVisible();
    const closed = page.locator('button.cal-day[aria-disabled="true"]').first();
    expect(await closed.evaluate((day) => getComputedStyle(day).opacity)).toBe('0.5');
  });

  test('the service step asks for the month early, and Bk-4 shows that answer without asking again', async ({ page, slugFor, guard }) => {
    await open(page, `/${slugFor('maria')}`);
    const prefetch = page.waitForRequest((request) => request.url().endsWith('/getSlots'));
    await page.getByTestId('service-glow').click();
    await prefetch;
    await page.getByTestId('continue').click();
    await expect(page.locator('button.cal-day[data-state="free"]').first()).toBeVisible();
    await expect(page.locator('[data-testid^="slot-"]').first()).toBeVisible();
    expect(guard.requests.filter((request) => request.url.endsWith('/getSlots'))).toHaveLength(1);
  });

  test('an add-on chosen after the prefetch asks for its own times', async ({ page, slugFor, guard }) => {
    await open(page, `/${slugFor('maria')}`);
    const first = page.waitForRequest((request) => request.url().endsWith('/getSlots'));
    await page.getByTestId('service-glow').click();
    await first;
    const second = page.waitForRequest((request) => request.url().endsWith('/getSlots') && (request.postData() ?? '').includes('led'));
    await page.locator('label', { has: page.getByTestId('addon-led') }).click();
    await second;
    await page.getByTestId('continue').click();
    await expect(page.locator('button.cal-day[data-state="free"]').first()).toBeVisible();
    // The plain service and the one with the add-on; Bk-4 used the second.
    expect(guard.requests.filter((request) => request.url.endsWith('/getSlots'))).toHaveLength(2);
  });

  test('a prefetch that fails is silent: Bk-4 asks again and shows the free days', async ({ page, slugFor }) => {
    let calls = 0;
    await page.route(GET_SLOTS, async (route) => {
      calls += 1;
      if (calls === 1) await route.fulfill({ status: 503, contentType: 'application/json', body: JSON.stringify({ error: { status: 'UNAVAILABLE', message: 'cold' } }) });
      else await route.continue();
    });
    await open(page, `/${slugFor('maria')}`);
    await page.getByTestId('service-glow').click();
    await expect.poll(() => calls).toBe(1);
    await page.getByTestId('continue').click();
    await expect(page.locator('button.cal-day[data-state="free"]').first()).toBeVisible();
    await expect(page.getByRole('button', { name: 'Try again' })).toHaveCount(0);
    expect(calls).toBe(2);
  });

  test('a failed answer on Bk-4 keeps the error and Try again', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria')}`);
    await page.getByTestId('service-glow').click();
    await page.route(GET_SLOTS, (route) => route.fulfill({ status: 503, contentType: 'application/json', body: JSON.stringify({ error: { status: 'UNAVAILABLE', message: 'down' } }) }));
    await page.getByTestId('continue').click();
    // A reload starts Bk-4 with an empty cache, so its own request is the one that fails.
    await page.reload();
    await expect(page.getByRole('button', { name: 'Try again' })).toBeVisible();
    await expect(page.getByTestId('cal-loading')).toHaveText('');
    await page.unroute(GET_SLOTS);
    await page.getByRole('button', { name: 'Try again' }).click();
    await expect(page.locator('button.cal-day[data-state="free"]').first()).toBeVisible();
  });
});
