// D164 on the site: the mist stands behind the first page only (and the pages that end something), rests by itself after
// 60 seconds, is still with Reduce Motion, is gone in forced colours and takes no tap. D163: choosing an option moves
// nothing on the page.

import { CUSTOM_FORM } from '../mock-server/fixtures';
import { expect, noHorizontalScroll, open, tap, test } from './support';

test.skip(({ lowEnd }) => lowEnd, 'the page is the same');

const states = (): { running: number; finished: number; seconds: number } => {
  const moving = document.getAnimations().filter((item) => item instanceof CSSAnimation && item.animationName.startsWith('mist-'));
  return {
    running: moving.filter((item) => item.playState === 'running').length,
    finished: moving.filter((item) => item.playState === 'finished').length,
    seconds: Math.max(0, ...moving.map((item) => Number(item.effect?.getComputedTiming().endTime ?? 0) / 1000)),
  };
};

test('the first page stands on the mist, it rests after 60 seconds, and the next step has none', async ({ page, slugFor }) => {
  await open(page, `/${slugFor('maria')}`);
  await expect(page.locator('.mist > i')).toHaveCount(4);
  const moving = await page.evaluate(states);
  expect(moving.running).toBe(4);
  expect(moving.seconds).toBeCloseTo(60, 1);
  await page.evaluate(() => { for (const item of document.getAnimations()) item.currentTime = 60_100; });
  expect((await page.evaluate(states)).running).toBe(0);
  await noHorizontalScroll(page);
  // Every place of the page still answers to a tap: the mist lies under it.
  await page.getByTestId('service-brazilian').click();
  await expect(page.getByTestId('continue')).toBeVisible();
  await expect(page.getByTestId('mist')).toHaveCount(0);
});

test('choosing an option moves nothing', async ({ page, mock, slugFor }) => {
  await page.setViewportSize({ width: 320, height: 640 });
  const link = await mock.seedFormLink(slugFor('maria'), 'custom');
  await open(page, `/f/${link.token}`);
  await expect(page.getByTestId('cl10-step')).toBeVisible();
  // In page coordinates: the tap may scroll the row out from under the bar, which is not the row moving.
  const boxes = () => page.locator('label.option').evaluateAll((rows) => rows.map((row) => { const box = row.getBoundingClientRect(); return { x: box.x + window.scrollX, y: box.y + window.scrollY, width: box.width, height: box.height }; }));
  // The question has arrived: its entrance is over (the first page's mist keeps drifting behind it, and moves no row).
  await page.evaluate(() => Promise.allSettled(document.getAnimations().filter((item) => !(item instanceof CSSAnimation && item.animationName.startsWith('mist-'))).map((item) => item.finished)));
  const before = await boxes();
  await tap(page, `cl10-option-${CUSTOM_FORM.questions.filter((item) => item.kind !== 'section')[0]?.options[1]?.id ?? ''}`);
  // The row gives a little under the finger and comes back.
  await expect.poll(boxes).toEqual(before);
});

test('with Reduce Motion the mist is still', async ({ browser, slugFor }) => {
  const context = await browser.newContext({ reducedMotion: 'reduce', locale: 'en-US' });
  const page = await context.newPage();
  await open(page, `/${slugFor('maria')}`);
  await expect(page.getByTestId('mist')).toBeAttached();
  expect((await page.evaluate(states)).seconds).toBe(0);
  await context.close();
});

test('in forced colours there is no mist', async ({ page, browserName, slugFor }) => {
  test.skip(browserName !== 'chromium', 'Chromium emulates the setting');
  await page.emulateMedia({ forcedColors: 'active' });
  await open(page, `/${slugFor('maria')}`);
  expect(await page.getByTestId('mist').evaluate((element) => getComputedStyle(element).display)).toBe('none');
});
