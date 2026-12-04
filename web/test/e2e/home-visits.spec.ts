// D116, home visits (lite): the hero line per mode, the "Where?" choice of a both page and what it sends, a
// home-visits-only page, and the pages after booking, which say "At your home" from the server's answer and never
// show her address (nor put it in the calendar file). Keyboard and screen-reader semantics of the choice, Arabic,
// 320, 390 and 1440 px, dark mode, axe. Screenshots go to HOME_SHOTS when set (else the test's output folder).

import { readFileSync } from 'node:fs';
import { join } from 'node:path';

import AxeBuilder from '@axe-core/playwright';
import type { Page, TestInfo } from '@playwright/test';

import { chooseSlot, confirmFirstVisit, fillYou, verify } from './flows';
import { expect, mainText, noHorizontalScroll, open, tap, test, type Guard } from './support';

const HOUR = 60;

async function shot(page: Page, testInfo: TestInfo, name: string): Promise<void> {
  if (testInfo.project.name !== 'chromium') return;
  const folder = process.env['HOME_SHOTS'];
  await page.screenshot({ path: folder === undefined ? testInfo.outputPath(`${name}.png`) : join(folder, `${name}.png`), fullPage: true, animations: 'disabled' });
}

/**
 * In a window as tall as the page. With the airier rows (D160) the first service starts under the sticky bar of a Pixel 7,
 * and axe's target-size rule reads what the bar covers at this scroll position as too small (R2-01,
 * display-settings.spec.ts). With nothing under the bar the rule still measures every target.
 */
async function scan(page: Page, label: string): Promise<void> {
  const viewport = page.viewportSize();
  if (viewport) {
    const pageHeight = await page.evaluate(() => document.documentElement.scrollHeight);
    await page.setViewportSize({ width: viewport.width, height: Math.max(viewport.height, pageHeight + 200) });
  }
  const results = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa', 'best-practice']).analyze();
  if (viewport) await page.setViewportSize(viewport);
  expect(results.violations.map((violation) => `${violation.id}: ${violation.nodes.map((node) => node.target.join(' ')).join(', ')}`), `axe on ${label}`).toEqual([]);
}

/** Bk-1 to Bk-2 with a "Where?" answer (null: leave the default), then on to the confirmation or the request. */
async function bookWhere(page: Page, slug: string, where: 'studio' | 'home' | null): Promise<void> {
  await open(page, `/${slug}`);
  await page.getByTestId('service-glow').click();
  if (where !== null) await tap(page, `where-${where}`);
  await page.getByTestId('continue').click();
  await chooseSlot(page);
  await fillYou(page);
  await verify(page);
  await confirmFirstVisit(page);
}

function sentPlace(guard: Guard): unknown[] {
  return guard.requests
    .filter((request) => request.url.endsWith('/api/createBooking'))
    .map((request) => (JSON.parse(request.body ?? '{}') as { data: Record<string, unknown> }).data['atClientHome']);
}

/** The calendar file and the Google Calendar link of the sheet, read while it is open. */
async function calendar(page: Page): Promise<{ ics: string; google: string }> {
  await page.getByTestId('add-calendar').click();
  const google = decodeURIComponent((await page.getByTestId('google-calendar').getAttribute('href')) ?? '');
  const download = page.waitForEvent('download');
  await page.getByTestId('ics-download').click();
  const ics = readFileSync(await (await download).path(), 'utf8').replace(/\r\n /g, '');
  await page.keyboard.press('Escape');
  await expect(page.getByTestId('calendar-sheet')).toBeHidden();
  return { ics, google };
}

test.describe('home visits (D116)', () => {
  test.skip(({ lowEnd }) => lowEnd, 'not a performance test');

  test('the hero line under her name follows her mode, her words isolated', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria')}`);
    await expect(page.getByTestId('hero-place')).toHaveText('São Paulo');
    await open(page, `/${slugFor('maria-studio')}`);
    await expect(page.getByTestId('hero-place')).toHaveText('São Paulo');
    await expect(page.getByTestId('hero-place').locator('bdi')).toHaveText('São Paulo');

    await open(page, `/${slugFor('maria-home')}`);
    await expect(page.getByTestId('hero-place')).toHaveText('Home visits · Zona Sul e Centro');
    await expect(page.getByTestId('hero-place').locator('bdi')).toHaveText('Zona Sul e Centro');
    // The icon is decoration: the line is read as its text alone.
    await expect(page.getByTestId('hero-place').locator('svg')).toHaveAttribute('aria-hidden', 'true');

    await open(page, `/${slugFor('maria-both')}`);
    await expect(page.getByTestId('hero-place')).toHaveText('São Paulo · Home visits too');
    await expect(page.getByTestId('hero-place').locator('bdi')).toHaveText('São Paulo');
  });

  test('both: "At your home" sends atClientHome true; Bk-8 and Bk-9 say it with no address, the calendar has no place', async ({ page, guard, mock, slugFor }) => {
    const slug = slugFor('maria-both');
    await open(page, `/${slug}/service`);
    await expect(page.getByTestId('where-studio')).toBeChecked();
    await expect(page.getByTestId('where-note')).toHaveText('For a home visit, Maria will message you on WhatsApp for your address.');
    await bookWhere(page, slug, 'home');

    expect(sentPlace(guard)).toEqual([true]);
    await expect(page.getByTestId('home-visit')).toContainText('Where');
    await expect(page.getByTestId('home-visit-where')).toHaveText('At your home');
    await expect(page.getByTestId('home-visit-next')).toHaveText('Maria will message you on WhatsApp for your address.');
    await expect(page.getByTestId('booking-rules')).toBeVisible();
    await expect(page.getByTestId('place')).toHaveCount(0);
    expect(await mainText(page)).not.toContain('Rua Augusta');
    const { ics, google } = await calendar(page);
    expect(ics).not.toContain('LOCATION');
    expect(ics).not.toContain('maps');
    expect(ics).not.toContain('São Paulo');
    expect(google).not.toContain('location=');

    const [booking] = await mock.bookings(slug);
    expect(booking?.atClientHome).toBe(true);

    await page.getByTestId('view-appointment').click();
    await expect(page.getByTestId('actions')).toBeVisible();
    await expect(page.getByTestId('home-visit-where')).toHaveText('At your home');
    await expect(page.getByTestId('place')).toHaveCount(0);
    expect(await mainText(page)).not.toContain('Rua Augusta');
    const manage = await calendar(page);
    expect(manage.ics).not.toContain('LOCATION');
    expect(manage.google).not.toContain('location=');
  });

  test('both, left at the studio: nothing about the place is sent and her address shows as before', async ({ page, guard, slugFor }) => {
    await bookWhere(page, slugFor('maria-both'), null);
    expect(sentPlace(guard)).toEqual([undefined]);
    await expect(page.getByTestId('place')).toContainText('Rua Augusta 1200, sala 4');
    await expect(page.getByTestId('home-visit')).toHaveCount(0);
  });

  test('a studio page has no choice and never sends atClientHome', async ({ page, guard, slugFor }) => {
    await open(page, `/${slugFor('maria-studio')}/service`);
    await expect(page.getByTestId('option-glow')).toBeVisible();
    await expect(page.getByTestId('where-choice')).toHaveCount(0);
    await expect(page.getByTestId('where-note')).toHaveCount(0);
    await bookWhere(page, slugFor('maria-studio'), null);
    expect(sentPlace(guard)).toEqual([undefined]);
    await expect(page.getByTestId('home-visit')).toHaveCount(0);
  });

  test('a home-visits-only page shows no choice, sends nothing, and the server makes it a home visit', async ({ page, guard, mock, slugFor }) => {
    const slug = slugFor('maria-home');
    await open(page, `/${slug}/service`);
    await expect(page.getByTestId('option-glow')).toBeVisible();
    await expect(page.getByTestId('where-choice')).toHaveCount(0);
    await expect(page.getByTestId('where-note')).toHaveText('For a home visit, Maria will message you on WhatsApp for your address.');
    await bookWhere(page, slug, null);
    expect(sentPlace(guard)).toEqual([undefined]);
    await expect(page.getByTestId('home-visit-where')).toHaveText('At your home');
    await expect(page.getByTestId('place')).toHaveCount(0);
    expect((await mock.bookings(slug))[0]?.atClientHome).toBe(true);
  });

  test('a home-visit request (Bk-10) and its page say "At your home"', async ({ page, slugFor }) => {
    await bookWhere(page, slugFor('maria-both-approval'), 'home');
    await expect(page.getByTestId('request-sent')).toBeVisible();
    await expect(page.getByTestId('home-visit-where')).toHaveText('At your home');
    await page.getByTestId('view-request').click();
    await expect(page.getByTestId('pending')).toBeVisible();
    await expect(page.getByTestId('home-visit-where')).toHaveText('At your home');
  });

  test('without her WhatsApp the lines do not promise WhatsApp', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria-both-nowa');
    await open(page, `/${slug}/service`);
    await expect(page.getByTestId('where-note')).toHaveText('For a home visit, Maria will message you for your address.');
    const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR, atClientHome: true });
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('home-visit-next')).toHaveText('Maria will message you for your address.');
  });

  test('the choice is one named radio group: Tab reaches the chosen one, the arrows choose, the note describes it', async ({ page, slugFor, browserName }) => {
    await open(page, `/${slugFor('maria-both')}/service`);
    const group = page.getByRole('radiogroup', { name: 'Where?' });
    await expect(group).toBeVisible();
    await expect(group).toHaveAccessibleDescription('For a home visit, Maria will message you on WhatsApp for your address.');
    await expect(group.getByRole('radio')).toHaveCount(2);
    await expect(group.getByRole('radio', { name: 'At the studio' })).toBeChecked();
    await expect(group.getByRole('radio', { name: 'At your home' })).not.toBeChecked();

    if (browserName === 'chromium') {
      // Tab from the services lands on the chosen segment (one stop for the group), with the ring every choice has.
      await page.getByTestId('option-glow').focus();
      await page.keyboard.press('Tab');
      await expect(group.getByRole('radio', { name: 'At the studio' })).toBeFocused();
      const ring = await page.evaluate(() => getComputedStyle(document.querySelector('input[name="where"]:focus-visible + span') ?? document.body).outlineStyle);
      expect(ring).toBe('solid');
    } else {
      await group.getByRole('radio', { name: 'At the studio' }).focus();
    }
    await page.keyboard.press('ArrowRight');
    await expect(group.getByRole('radio', { name: 'At your home' })).toBeChecked();
    await expect(group.getByRole('radio', { name: 'At your home' })).toBeFocused();
    await page.keyboard.press('ArrowLeft');
    await expect(group.getByRole('radio', { name: 'At the studio' })).toBeChecked();

    // 44 px targets.
    for (const segment of await page.locator('[data-testid="where-choice"] .segmented label').all()) {
      expect((await segment.boundingBox())?.height ?? 0).toBeGreaterThanOrEqual(44);
    }
    // Kept with the draft: a reload keeps "At your home".
    await tap(page, 'where-home');
    await page.reload();
    await expect(page.getByTestId('where-home')).toBeChecked();
  });

  test('screens at 320, 390 and 1440 px fit without sideways scroll and keep every segment word whole', async ({ page, slugFor }, testInfo) => {
    for (const width of [320, 390, 1440]) {
      await page.setViewportSize({ width, height: 900 });
      await open(page, `/${slugFor('maria-both')}/service`);
      await expect(page.getByTestId('where-choice')).toBeVisible();
      await noHorizontalScroll(page);
      for (const word of await page.locator('[data-testid="where-choice"] .segmented span').all()) {
        expect(await word.evaluate((element) => element.scrollWidth <= element.clientWidth)).toBe(true);
      }
    }
    await shot(page, testInfo, 'en-light-1440-bk2-where');
  });

  test.describe('dark mode', () => {
    test.use({ colorScheme: 'dark', reducedMotion: 'reduce' });
    test.skip(({ browserName }) => browserName !== 'chromium', 'axe runs on Chromium');

    test('Bk-1, Bk-2 and the home-visit confirmation pass axe in dark mode', async ({ page, slugFor }) => {
      const slug = slugFor('maria-both');
      await open(page, `/${slug}`);
      await scan(page, 'Bk-1 both, dark');
      await open(page, `/${slug}/service`);
      await tap(page, 'where-home');
      await scan(page, 'Bk-2 where, dark');
      await bookWhere(page, slug, 'home');
      await expect(page.getByTestId('home-visit')).toBeVisible();
      await scan(page, 'Bk-8 home visit, dark');
    });
  });

  test.describe('light, axe', () => {
    test.use({ reducedMotion: 'reduce' });
    test.skip(({ browserName }) => browserName !== 'chromium', 'axe runs on Chromium');

    test('Bk-2 with the choice, Bk-9 of a home visit pass axe', async ({ page, mock, slugFor }) => {
      const slug = slugFor('maria-both');
      await open(page, `/${slug}/service`);
      await scan(page, 'Bk-2 where');
      const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR, atClientHome: true });
      await open(page, `/m/${token}`);
      await expect(page.getByTestId('home-visit')).toBeVisible();
      await scan(page, 'Bk-9 home visit');
    });
  });

  test.describe('Arabic, right to left', () => {
    test.use({ locale: 'ar', reducedMotion: 'reduce' });

    test('the hero and the choice mirror, the city stays isolated, and the arrows follow the reading direction', async ({ page, slugFor }, testInfo) => {
      await page.setViewportSize({ width: 390, height: 844 });
      const slug = slugFor('maria-both');
      await open(page, `/${slug}`);
      await expect(page.locator('html')).toHaveAttribute('dir', 'rtl');
      await expect(page.getByTestId('hero-place')).toContainText('خدمة منزلية');
      await expect(page.getByTestId('hero-place').locator('bdi')).toHaveText('São Paulo');
      await shot(page, testInfo, 'ar-light-390-bk1-both');
      await open(page, `/${slug}/service`);
      const studio = await page.locator('label', { has: page.getByTestId('where-studio') }).boundingBox();
      const home = await page.locator('label', { has: page.getByTestId('where-home') }).boundingBox();
      // The first option sits on the right in Arabic.
      expect((studio?.x ?? 0)).toBeGreaterThan(home?.x ?? 0);
      await noHorizontalScroll(page);
      await page.getByTestId('where-studio').focus();
      await page.keyboard.press('ArrowDown');
      await expect(page.getByTestId('where-home')).toBeChecked();
      if (testInfo.project.name === 'chromium') {
        // Chromium mirrors the side arrows in right-to-left: the right arrow goes back to the first option.
        await page.keyboard.press('ArrowRight');
        await expect(page.getByTestId('where-studio')).toBeChecked();
        await tap(page, 'where-home');
      }
      await shot(page, testInfo, 'ar-light-390-bk2-where');
      if (testInfo.project.name === 'chromium') await scan(page, 'Bk-2 where, Arabic');
    });
  });
});

// MARK: - Screenshots for review (Chromium only): pt-BR, en, de; light and dark; 390, 1440 and 320 px; Arabic above.

const SHOTS: readonly { locale: string; tag: string; scheme: 'light' | 'dark'; width: number }[] = [
  { locale: 'pt-BR', tag: 'pt-BR', scheme: 'light', width: 390 },
  { locale: 'pt-BR', tag: 'pt-BR', scheme: 'dark', width: 390 },
  { locale: 'pt-BR', tag: 'pt-BR', scheme: 'light', width: 1440 },
  { locale: 'pt-BR', tag: 'pt-BR', scheme: 'dark', width: 320 },
  { locale: 'en-US', tag: 'en', scheme: 'light', width: 390 },
  { locale: 'en-US', tag: 'en', scheme: 'dark', width: 390 },
  { locale: 'en-US', tag: 'en', scheme: 'light', width: 320 },
  { locale: 'de', tag: 'de', scheme: 'light', width: 390 },
  { locale: 'de', tag: 'de', scheme: 'dark', width: 1440 },
  { locale: 'de', tag: 'de', scheme: 'light', width: 320 },
];

for (const { locale, tag, scheme, width } of SHOTS) {
  test.describe(`screenshots ${tag} ${scheme} ${width}`, () => {
    test.use({ locale, colorScheme: scheme, reducedMotion: 'reduce', viewport: { width, height: 844 } });
    test.skip(({ browserName, lowEnd }) => browserName !== 'chromium' || lowEnd, 'screenshots on Chromium');

    test('home-visit screens', async ({ page, mock, slugFor }, testInfo) => {
      test.slow();
      const name = `${tag}-${scheme}-${width}`;
      const slug = slugFor('maria-both');
      await open(page, `/${slug}`);
      await expect(page.getByTestId('hero-place')).toBeVisible();
      await shot(page, testInfo, `${name}-bk1-both`);
      await open(page, `/${slug}/service`);
      await tap(page, 'where-home');
      await noHorizontalScroll(page);
      await shot(page, testInfo, `${name}-bk2-where`);
      if (width === 320) return;
      await open(page, `/${slugFor('maria-home')}`);
      await shot(page, testInfo, `${name}-bk1-home`);
      await bookWhere(page, slug, 'home');
      await expect(page.getByTestId('home-visit')).toBeVisible();
      await shot(page, testInfo, `${name}-bk8-home`);
      const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR, atClientHome: true });
      await open(page, `/m/${token}`);
      await expect(page.getByTestId('home-visit')).toBeVisible();
      await shot(page, testInfo, `${name}-bk9-home`);
      if (tag === 'en' && scheme === 'light') {
        // For comparison with the pages before D116: a studio page, its guests segments, and a home-visit request.
        await open(page, `/${slugFor('maria')}`);
        await shot(page, testInfo, `${name}-bk1-studio`);
        await open(page, `/${slugFor('maria')}/service`);
        await shot(page, testInfo, `${name}-bk2-studio`);
        await bookWhere(page, slugFor('maria-both-approval'), 'home');
        await expect(page.getByTestId('request-sent')).toBeVisible();
        await shot(page, testInfo, `${name}-bk10-home`);
      }
    });
  });
}
