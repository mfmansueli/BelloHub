// WCAG 3.2.6 Consistent Help (accessibility-excellence.md §2.5): the way to reach the professional, when it is not the
// page's own action, sits in one help slot at the end of the main area (Layout.tsx), after the page's content and
// before the brand line, on every page that has it: the "Questions?" row, the WhatsApp button and the calm line when
// she published no number. Messaging as the page's primary action stays in the action bar.

import type { Page } from '@playwright/test';

import { EMAIL_CODE } from './flows';
import { expect, open, test } from './support';

const HOUR = 60;

interface Placement {
  readonly slot: boolean;
  readonly waysOutsideSlot: number;
  readonly lastLinkInSlot: boolean;
  readonly onlyBrandAfter: boolean;
}

/** Where the help sits in main (sheets are not part of the page order). */
async function placement(page: Page): Promise<Placement> {
  return page.evaluate((): Placement => {
    const main = document.getElementById('main');
    if (main === null) throw new Error('no main');
    const slot = main.querySelector('.help-slot');
    const outsideDialogs = (selector: string): Element[] => [...main.querySelectorAll(selector)].filter((element) => element.closest('dialog') === null);
    const ways = outsideDialogs('[data-testid="message-pro"], [data-testid="no-number"]');
    // The brand line's own link (the accessibility statement, on every page) is the page frame, not a way to get help.
    const links = outsideDialogs('a[href]').filter((link) => link.closest('.by') === null);
    const last = links.at(-1);
    const after: Element[] = [];
    for (let next = slot?.nextElementSibling ?? null; next !== null; next = next.nextElementSibling) if (next.tagName !== 'DIALOG') after.push(next);
    return {
      slot: slot !== null,
      waysOutsideSlot: ways.filter((way) => slot === null || !slot.contains(way)).length,
      lastLinkInSlot: slot !== null && (slot.querySelector('a[href]') === null || (last !== undefined && slot.contains(last))),
      onlyBrandAfter: after.every((element) => element.classList.contains('by')),
    };
  });
}

async function expectHelpAtTheEnd(page: Page, label: string): Promise<void> {
  expect(await placement(page), label).toEqual({ slot: true, waysOutsideSlot: 0, lastLinkInSlot: true, onlyBrandAfter: true });
}

test.describe('one help slot at the end of the page (3.2.6)', () => {
  test.skip(({ lowEnd }) => lowEnd, 'not a performance test');

  test('the appointment page, a paused page without a number and the found list keep help in the same place', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR, email: 'helena@example.com' });

    await open(page, `/m/${token}`);
    await expect(page.getByTestId('actions')).toBeVisible();
    await expect(page.getByTestId('help-slot').getByTestId('message-pro')).toBeVisible();
    await expectHelpAtTheEnd(page, 'Bk-9 appointment');

    await open(page, `/${slugFor('maria-paused-nowa')}`);
    await expect(page.getByTestId('help-slot').getByTestId('no-number')).toBeVisible();
    await expectHelpAtTheEnd(page, 'Bk-1 paused, no number');

    await open(page, `/${slug}/find`);
    await page.getByTestId('email').fill('helena@example.com');
    await page.getByTestId('send-code').click();
    await page.getByTestId('code').fill(EMAIL_CODE);
    await page.getByTestId('find').click();
    await expect(page.getByTestId('found-count')).toBeVisible();
    await expect(page.getByTestId('help-slot').getByTestId('message-pro')).toBeVisible();
    await expectHelpAtTheEnd(page, 'Bk-11 found');
  });

  test('a page whose own action is messaging keeps it in the bar, not in the slot', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria-paused')}`);
    await expect(page.getByRole('region', { name: 'Actions' }).getByTestId('message-pro')).toBeVisible();
    expect((await placement(page)).waysOutsideSlot).toBe(0);
  });
});
