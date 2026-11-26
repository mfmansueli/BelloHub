import { expect, open, test } from './support';

const HOUR = 60;

// JOURNEY-04 (SV-01): the client's page says "Completed" and offers the check-in only after she closed the visit in her
// app; a past visit she has not closed yet reads as a past visit, still with the way to book the next one.
test.describe('a visit after its time (JOURNEY-04)', () => {
  test('a past visit she has not closed is a past visit, with no check-in row', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: -3 * HOUR, status: 'confirmed' });
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('status')).toHaveText(/past visit/i);
    await expect(page.getByTestId('checkin-link')).toHaveCount(0);
    await expect(page.getByTestId('book-next')).toBeVisible();
  });

  test('a visit she closed as completed says so and offers the check-in', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: -3 * HOUR, status: 'completed' });
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('status')).toHaveText(/completed/i);
    await expect(page.getByTestId('checkin-link')).toBeVisible();
    await expect(page.getByTestId('book-next')).toBeVisible();
  });

  test('a visit she marked missed offers neither the check-in nor "Completed"', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: -3 * HOUR, status: 'noShow' });
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('status')).toHaveText(/missed/i);
    await expect(page.getByTestId('checkin-link')).toHaveCount(0);
  });
});
