// D62-1: the "WhatsApp for clients" number she publishes becomes every "Message <name>" exit of the pages: a wa.me link
// to that number with a short text ready in the page language (the client taps send herself). Without a number no
// page shows a dead button. The server side (the number she publishes is the one the pages read) is
// firebase/functions/test/integration/publishedWhatsApp.test.ts.

import type { Locator } from '@playwright/test';

import { expect, open, test } from './support';

/** The number and the prefilled text of a wa.me link. */
async function waTarget(link: Locator): Promise<{ digits: string; text: string }> {
  const href = (await link.getAttribute('href')) ?? '';
  const url = new URL(href);
  expect(url.origin).toBe('https://wa.me');
  return { digits: url.pathname.slice(1), text: url.searchParams.get('text') ?? '' };
}

test.describe('the published WhatsApp buttons (D62-1)', () => {
  test('the paused page messages her number, with her name in the text', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria-paused')}`);
    const paused = await waTarget(page.getByTestId('message-pro'));
    expect(paused.digits).toBe('5511912345678');
    expect(paused.text).toContain('Maria');
  });

  test("the client's own link messages her, and another country's number keeps its country code", async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 50 * 60 });
    await open(page, `/m/${token}`);
    const hello = await waTarget(page.getByTestId('message-pro'));
    expect(hello.digits).toBe('5511912345678');
    expect(hello.text).toContain('Maria');

    const lisbon = await mock.seed({ slug: slugFor('maria-lisbon'), startsInMinutes: 50 * 60 });
    await open(page, `/m/${lisbon.token}`);
    expect((await waTarget(page.getByTestId('message-pro'))).digits).toBe('351912345678');
  });

  test('a change her rules leave to her goes to her WhatsApp, with her name in the text', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria-strict'), startsInMinutes: 5 * 60 });
    await open(page, `/m/${token}`);
    const rows = page.locator('[data-testid="actions"] a[href^="https://wa.me/"]');
    await expect(rows.first()).toBeVisible();
    for (const row of await rows.all()) {
      const target = await waTarget(row);
      expect(target.digits).toBe('5511912345678');
      expect(target.text).toContain('Maria');
    }
  });

  test('without a published number no page shows a WhatsApp button, and the page says so', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria-paused-nowa')}`);
    await expect(page.getByTestId('no-number')).toBeVisible();
    await expect(page.locator('a[href^="https://wa.me"]')).toHaveCount(0);
  });
});
