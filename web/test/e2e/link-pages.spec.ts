import { expect, open, tap, test } from './support';

const HOUR = 60;

// CV-LK1 and CV-LK2 (D281, D282): the check-in after a visit and "Your information", in the design of the link pages.
test.describe('the check-in after a visit (CV-LK1)', () => {
  test('offers four answers, the last one to talk to her, which arrives as the answer that needs her', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: -3 * HOUR, status: 'completed' });
    await open(page, `/m/${token}/checkin`);
    await expect(page.locator('[data-testid^="feeling-"]')).toHaveCount(4);
    await expect(page.getByRole('radio', { name: /^I want to talk to / })).toBeVisible();
    await expect(page.getByText('Irritated', { exact: true })).toHaveCount(0);
    await tap(page, 'feeling-reaction');
    await expect(page.getByTestId('worried')).toBeVisible();
    await page.getByTestId('send-checkin').click();
    await expect(page.getByTestId('checkin-reply')).toBeVisible();
    const [item] = await mock.inbox(slug);
    expect(item?.kind).toBe('checkin');
    expect(item?.payload['feeling']).toBe('reaction');
  });
});

test.describe('your information (CV-LK2)', () => {
  test('asks her for a copy or a deletion, says who gets the request, and keeps the sealed line', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 50 * HOUR });
    await open(page, `/m/${token}/data`);
    await expect(page.getByTestId('ask-copy')).toContainText('for a copy of my data');
    await expect(page.getByTestId('ask-copy')).toContainText('gets the request');
    await expect(page.getByTestId('ask-delete')).toContainText('gets the request');
    await expect(page.getByText(/Your health answers are sealed: only .+ can read them\./)).toBeVisible();
    await page.getByTestId('ask-copy').click();
    await expect(page.getByTestId('request-sealed')).toBeVisible();
  });
});
