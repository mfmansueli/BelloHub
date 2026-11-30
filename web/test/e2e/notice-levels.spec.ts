// D125 (docs/plans/notice-levels.md): notices by level. A level 1 status line has no box and keeps AA against what is
// really behind it (smaller, never fainter); a level 3 card keeps its tint and is the only boxed notice; one notice per
// place. Light and dark, measured on the rendered page, not on the tokens.

import type { Locator, Page } from '@playwright/test';

import { expect, open, test } from './support';

const HOUR = 60;

function luminance([r, g, b]: readonly number[]): number {
  const channel = (value: number): number => {
    const c = value / 255;
    return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  };
  return 0.2126 * channel(r ?? 0) + 0.7152 * channel(g ?? 0) + 0.0722 * channel(b ?? 0);
}

/** The text colour of an element and the first opaque background behind it, as rgb triples. */
async function colours(target: Locator): Promise<{ text: number[]; behind: number[] }> {
  return target.evaluate((element) => {
    const rgb = (value: string): number[] => (value.match(/[\d.]+/g) ?? []).map(Number);
    let node: Element | null = element;
    let behind: number[] = [255, 255, 255];
    while (node !== null) {
      const parts = rgb(getComputedStyle(node).backgroundColor);
      if (parts.length >= 3 && (parts[3] ?? 1) === 1) { behind = parts.slice(0, 3); break; }
      node = node.parentElement;
    }
    return { text: rgb(getComputedStyle(element).color).slice(0, 3), behind };
  });
}

async function ratio(target: Locator): Promise<number> {
  const { text, behind } = await colours(target);
  const [a, b] = [luminance(text), luminance(behind)].sort((x, y) => y - x);
  return ((a ?? 0) + 0.05) / ((b ?? 0) + 0.05);
}

async function background(target: Locator): Promise<string> {
  return target.evaluate((element) => getComputedStyle(element).backgroundColor);
}

async function boxed(page: Page): Promise<number> {
  return page.locator('.notice').count();
}

for (const colorScheme of ['light', 'dark'] as const) {
  test.describe(`notice levels (${colorScheme})`, () => {
    test.use({ colorScheme, reducedMotion: 'reduce' });

    test('a page that confirms first bookings says so in a line, with no box, at AA', async ({ page, slugFor }) => {
      await open(page, `/${slugFor('maria-approval')}`);
      const line = page.getByTestId('approval');
      await expect(line).toBeVisible();
      await expect(line).toHaveClass(/status-line/);
      expect(await background(line)).toBe('rgba(0, 0, 0, 0)');
      expect(await ratio(line)).toBeGreaterThanOrEqual(4.5);
      expect(await boxed(page)).toBe(0);
    });

    test('a paused page shows one card, and it keeps its tint and AA', async ({ page, slugFor }) => {
      await open(page, `/${slugFor('maria-paused')}`);
      const card = page.getByTestId('paused');
      await expect(card).toBeVisible();
      expect(await background(card)).not.toBe('rgba(0, 0, 0, 0)');
      expect(await ratio(card)).toBeGreaterThanOrEqual(4.5);
      expect(await boxed(page)).toBe(1);
      await expect(page.getByTestId('approval')).toHaveCount(0);
    });

    test('a request waiting for her yes: the status reads as a line under the chip, no card on the page', async ({ page, mock, slugFor }) => {
      const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 50 * HOUR, status: 'pendingApproval' });
      await open(page, `/m/${token}`);
      const line = page.getByTestId('pending');
      await expect(line).toBeVisible();
      await expect(line).toHaveClass(/status-line/);
      expect(await ratio(line.locator('.strong'))).toBeGreaterThanOrEqual(4.5);
      expect(await ratio(line)).toBeGreaterThanOrEqual(4.5);
      expect(await boxed(page)).toBe(0);
    });

    test('a declined move is one line under the title', async ({ page, mock, slugFor }) => {
      const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 50 * HOUR, declinedMoveMinutes: 72 * HOUR });
      await open(page, `/m/${token}`);
      const line = page.getByTestId('declined-move');
      await expect(line).toBeVisible();
      await expect(line).toHaveClass(/status-line/);
      expect(await ratio(line)).toBeGreaterThanOrEqual(4.5);
      await expect(page.getByTestId('asked-move')).toHaveCount(0);
      await expect(page.getByTestId('changed')).toHaveCount(0);
    });
  });
}
