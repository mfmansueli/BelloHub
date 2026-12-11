import { expect, open, tap, test, timesLoaded } from './support';

// D280 (BB11, BB12): her page preview at /v/<token>. The real booking screens, marked as a preview on every step,
// up to the time; nothing is held, booked or looked up, and the page is never indexed.
const BOOKING_CALLS = /\/api\/(getPublicPage|getSlots|holdSlot|getHold|createBooking|sendEmailCode|verifyEmailCode|joinWaitlist|findBookings|checkBookingGate)$/;

test.describe('page preview (D280)', () => {
  test('walks her page, a service and a time, and ends without booking anything', async ({ page, mock, slugFor, guard }) => {
    const slug = slugFor('maria');
    const token = await mock.seedPreview(slug);
    const response = await page.goto(`/v/${token}`);
    expect(response?.headers()['x-robots-tag']).toBe('noindex, nofollow');
    await expect(page.getByTestId('preview-banner')).toHaveText('Preview: nothing is booked from here.');
    await expect(page.locator('meta[name="robots"]')).toHaveAttribute('content', 'noindex, nofollow');
    await expect(page.getByTestId('find-link')).toHaveCount(0);

    await expect(page.getByTestId('book')).toHaveAttribute('href', `/v/${token}/service`);
    // As a client does on her page (flows.ts chooseService): the service on the page, then Continue.
    await page.getByTestId('service-brazilian').click();
    await expect(page).toHaveURL(new RegExp(`/v/${token}/service$`));
    await expect(page.getByTestId('preview-banner')).toBeVisible();
    await page.getByTestId('continue').click();

    await expect(page).toHaveURL(new RegExp(`/v/${token}/time$`));
    await expect(page.getByTestId('preview-banner')).toBeVisible();
    await timesLoaded(page);
    await expect(page.getByTestId('waitlist-open')).toHaveCount(0);
    await page.locator('[data-testid^="slot-"]').first().click();
    await page.getByTestId('continue').click();

    await expect(page).toHaveURL(new RegExp(`/v/${token}/end$`));
    await expect(page.getByTestId('preview-end')).toBeVisible();
    await expect(page.getByTestId('preview-banner')).toBeVisible();
    await tap(page, 'preview-restart');
    await expect(page).toHaveURL(new RegExp(`/v/${token}$`));

    expect(guard.requests.filter((request) => BOOKING_CALLS.test(request.url)).map((request) => request.url)).toEqual([]);
    expect(guard.requests.some((request) => request.url.endsWith('/api/getPreviewSlots'))).toBe(true);
    expect(await mock.bookings(slug)).toEqual([]);
  });

  test('a token that ended says so, with no page behind it', async ({ page, mock, slugFor }) => {
    const token = await mock.seedPreview(slugFor('maria'), true);
    await open(page, `/v/${token}`);
    await expect(page.getByTestId('preview-ended')).toBeVisible();
    await expect(page.getByTestId('book')).toHaveCount(0);
  });
});
