import type { Page } from '@playwright/test';

import { expect, mainText, noHorizontalScroll, open, test, showDayWithTwoTimes } from './support';

const HOUR = 60;

test.describe('managing a booking from its link (Bk-9)', () => {
  test('shows the booking, the policy note and the actions, and never puts the token in an API URL', async ({ page, mock, guard, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR });
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('booking-card')).toBeVisible();
    await expect(page.getByTestId('policy-note')).toContainText(/free/i);
    await expect(page.getByTestId('actions')).toBeVisible();
    await noHorizontalScroll(page);
    const apiCalls = guard.requests.filter((request) => new URL(request.url).pathname.startsWith('/api/'));
    expect(apiCalls.length).toBeGreaterThan(0);
    for (const call of apiCalls) expect(call.url, 'a token in a URL would end up in logs and referrers').not.toContain(token);
  });

  test('confirms presence with one tap', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 20 * HOUR });
    await open(page, `/m/${token}`);
    // WEB-12: the booking already holds her e-mail and phone, so the answer is the whole card.
    await expect(page.getByTestId('attend')).toBeVisible();
    await expect(page.getByTestId('attend-email')).toHaveCount(0);
    await expect(page.getByTestId('attend-phone')).toHaveCount(0);
    await page.getByTestId('attend-yes').click();
    await expect(page.getByTestId('attend-thanks')).toBeVisible();
    await expect.poll(async () => (await mock.bookings(slug))[0]?.clientConfirmedAt).not.toBeNull();
  });

  test('asks only for the contact the booking does not hold (WEB-12)', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 20 * HOUR, email: '' });
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('attend-email')).toBeVisible();
    await expect(page.getByTestId('attend-confirm-email')).toBeVisible();
    await expect(page.getByTestId('attend-phone')).toHaveCount(0);
  });

  test('confirms presence with double-entry email and phone verification', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    // A booking with neither contact (one she added by hand, say): both fields are asked for.
    const { token } = await mock.seed({ slug, startsInMinutes: 20 * HOUR, email: '', phone: '' });
    await open(page, `/m/${token}`);

    // Fill mismatched emails
    await page.getByTestId('attend-email').fill('client@example.com');
    await page.getByTestId('attend-confirm-email').fill('other@example.com');
    await page.getByTestId('attend-yes').click();
    await expect(page.getByTestId('attend-thanks')).toHaveCount(0);

    // Fix email to match
    await page.getByTestId('attend-confirm-email').fill('client@example.com');

    // Fill mismatched phones
    await page.getByTestId('attend-phone').fill('11912345678');
    await page.getByTestId('attend-confirm-phone').fill('11961234567');
    await page.getByTestId('attend-yes').click();
    await expect(page.getByTestId('attend-thanks')).toHaveCount(0);

    // Fix phone to match
    await page.getByTestId('attend-confirm-phone').fill('11912345678');
    await page.getByTestId('attend-yes').click();

    await expect(page.getByTestId('attend-thanks')).toBeVisible();
    await expect.poll(async () => (await mock.bookings(slug))[0]?.clientConfirmedAt).not.toBeNull();
    const updated = (await mock.bookings(slug))[0];
    expect(updated?.client.email).toBe('client@example.com');
  });

  test('says "I cannot come" and points to reschedule or cancel', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 20 * HOUR });
    await open(page, `/m/${token}`);
    await page.getByTestId('attend-no').click();
    await expect(page.getByTestId('attend-no-text')).toBeVisible();
  });

  test('tells the professional the client is running late and shows the grace', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 1 * HOUR });
    await open(page, `/m/${token}`);
    await page.getByTestId('late-10').click();
    await expect(page.getByTestId('late')).toContainText(/10/);
    await expect.poll(async () => (await mock.bookings(slug))[0]?.lateByMinutes).toBe(10);
  });

  test('a running-late time is sent once: chips wait while it is on its way, and the same time is not sent again (WEB-19)', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 1 * HOUR });
    let reports = 0;
    page.on('request', (request) => {
      if (request.method() === 'POST' && request.url().includes('reportLate')) reports += 1;
    });
    await open(page, `/m/${token}`);
    await page.getByTestId('late-10').click();
    await expect(page.getByTestId('late-10')).toHaveAttribute('aria-pressed', 'true');
    await expect(page.getByTestId('late-10')).toBeEnabled();
    await page.getByTestId('late-10').click();
    await expect.poll(async () => (await mock.bookings(slug))[0]?.lateByMinutes).toBe(10);
    expect(reports).toBe(1);
  });

  test('an unknown link names nobody, and a malformed path is not found', async ({ page }) => {
    // A guessed token must not tell the guesser whether it ever existed.
    await open(page, '/m/AAAAAAAAAAAAAAAAAAAAAA');
    await expect(page.getByTestId('expired')).toBeVisible();
    await expect(page.getByTestId('expired-book')).toHaveCount(0);
    await expect(page.getByTestId('message-pro')).toHaveCount(0);
    await open(page, '/m/short');
    await expect(page.getByTestId('not-found')).toBeVisible();
  });

  test('a link of a visit long over leads to her booking page and to Find my appointment (WEB-05)', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const expired = await mock.seedExpired(slug);
    await open(page, `/m/${expired}`);
    await expect(page.getByTestId('expired')).toContainText('This link was for a visit that is over');
    await expect(page.getByTestId('expired-find')).toHaveAttribute('href', `/${slug}/find`);
    const book = page.getByTestId('expired-book');
    await expect(book).toHaveText('Book with Maria');
    await book.click();
    await expect(page).toHaveURL(new RegExp(`/${slug}$`));
    await expect(page.locator('[data-testid^="service-"]').first()).toBeVisible();
    // Still nothing about the client or the visit.
    await expect(page.getByTestId('message-pro')).toHaveCount(0);
  });

  test('a link seven days after the visit leads to her page the same way', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: -8 * 24 * HOUR, status: 'completed' });
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('expired-book')).toHaveAttribute('href', `/${slug}`);
  });

  test('a strict professional sends reschedule and late cancellations to WhatsApp', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria-strict'), startsInMinutes: 5 * HOUR });
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('reschedule')).toHaveAttribute('href', /^https:\/\/wa\.me\/\d+\?text=/);
    await expect(page.getByTestId('cancel')).toHaveAttribute('href', /^https:\/\/wa\.me\/\d+\?text=/);
  });

  test('a change she declined is said on the page, and the visit stays where it was (CROSS-SYSTEM-09)', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 50 * HOUR, declinedMoveMinutes: 24 * HOUR });
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('declined-move')).toBeVisible();
    await expect(page.getByTestId('asked-move')).toHaveCount(0);
    await expect(page.getByTestId('status')).not.toHaveText(/requested/i);
  });

  test('without her number the message rows say so instead of leading nowhere (D62-1)', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria-strict-nowa'), startsInMinutes: 5 * HOUR });
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('reschedule-no-number')).toBeVisible();
    await expect(page.getByTestId('cancel-no-number')).toBeVisible();
    await expect(page.locator('[data-testid="actions"] a[href^="https://wa.me"]')).toHaveCount(0);
    await open(page, `/m/${token}/cancel`);
    await expect(page.getByTestId('no-number')).toBeVisible();
    await expect(page.getByTestId('message-pro')).toHaveCount(0);
  });
});

test.describe('rescheduling (Cl-9)', () => {
  test('moves a booking inside the free window straight to the new time @core', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR });
    const before = (await mock.bookings(slug))[0]?.startsAt;
    await open(page, `/m/${token}`);
    await page.getByTestId('reschedule').click();
    await expect(page.getByTestId('current-time')).toBeVisible();
    const slots = page.locator('[data-testid^="slot-"]');
    await showDayWithTwoTimes(page);
    const target = ((await slots.nth(1).getAttribute('data-testid')) ?? '').replace('slot-', '');
    await slots.nth(1).click();
    await page.getByTestId('confirm-reschedule').click();
    await expect(page.getByTestId('done-text')).toBeVisible();
    const [after] = await mock.bookings(slug);
    expect(after?.startsAt).toBe(new Date(target).toISOString());
    expect(after?.startsAt).not.toBe(before);
    expect(after?.rescheduleCount).toBe(1);
    await page.getByTestId('back-to-appointment').click();
    await expect(page.getByTestId('booking-card')).toContainText(new RegExp(String(new Date(target).getUTCDate())));
  });

  test('a request sent and then the visit canceled: Bk-9 no longer says the move is waiting (JOURNEY-16)', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 5 * HOUR });
    await open(page, `/m/${token}/reschedule`);
    await page.locator('[data-testid^="slot-"]').first().click();
    await page.getByTestId('confirm-reschedule').click();
    await expect(page.getByTestId('done-text')).toBeVisible();
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('asked-move')).toBeVisible();
    await open(page, `/m/${token}/cancel`);
    await page.getByTestId('confirm-cancel').click();
    await expect(page.getByTestId('done-text')).toBeVisible();
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('cancelled')).toBeVisible();
    await expect(page.getByTestId('asked-move')).toHaveCount(0);
  });

  test('after the free window it sends a request the professional answers, and the current time stays held', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 5 * HOUR });
    await open(page, `/m/${token}/reschedule`);
    const slots = page.locator('[data-testid^="slot-"]');
    await expect(slots.first()).toBeVisible();
    await slots.first().click();
    await page.getByTestId('note').fill('Something came up at work');
    await page.getByTestId('confirm-reschedule').click();
    await expect(page.getByTestId('done-text')).toBeVisible();
    await expect.poll(async () => (await mock.rescheduleRequests(slug)).length).toBe(1);
    const [booking] = await mock.bookings(slug);
    expect(booking?.status).toBe('confirmed');
  });

  test('after the limit of changes it sends the person to the professional instead', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 50 * HOUR, rescheduleCount: 2 });
    await open(page, `/m/${token}/reschedule`);
    await expect(page.getByTestId('message-pro')).toBeVisible();
    await expect(page.getByTestId('confirm-reschedule')).toHaveCount(0);
  });
});

test.describe('after the visit: book again (WEB-06)', () => {
  test('a completed visit offers the next one with the same service and her details kept @core', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: -3 * HOUR, status: 'completed' });
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('status')).toHaveText(/completed/i);
    await expect(page.getByTestId('checkin-link')).toBeVisible();
    const next = page.getByTestId('book-next');
    await expect(next).toBeVisible();
    await next.getByTestId('book-again').click();
    await expect(page).toHaveURL(new RegExp(`/m/${token}/rebook$`));
    const slots = page.locator('[data-testid^="slot-"]');
    await expect(slots.first()).toBeVisible();
    await slots.first().click();
    await page.getByTestId('rebook').click();
    await expect(page.getByTestId('done-text')).toBeVisible();
    // The visit she closed stays completed (JOURNEY-04); the new one is confirmed.
    expect((await mock.bookings(slug)).map((booking) => booking.status).sort()).toEqual(['completed', 'confirmed']);
  });

  test('a missed visit says so plainly and offers another time instead of nothing', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: -3 * HOUR, status: 'noShow' });
    await open(page, `/m/${token}`);
    const missed = page.getByTestId('missed');
    await expect(missed).toContainText(/missed/i);
    await expect(page.getByTestId('actions')).toHaveCount(0);
    await missed.getByTestId('book-again').click();
    await expect(page).toHaveURL(new RegExp(`/m/${token}/rebook$`));
    await expect(page.locator('[data-testid^="slot-"]').first()).toBeVisible();
  });
});

test.describe('the reschedule and book-again calendars reach the whole window (WEB-10)', () => {
  /** The last free day the calendar offers, turning to the next month while it can. */
  async function lastFreeDay(page: Page): Promise<string> {
    await expect(page.locator('[data-state="free"]').first()).toBeVisible();
    for (;;) {
      const next = page.getByTestId('cal-next');
      if ((await next.getAttribute('aria-disabled')) === 'true') break;
      await next.click();
    }
    // The last month of the window may hold no free day of it: step back until one shows.
    while ((await page.locator('[data-state="free"]').count()) === 0) await page.getByTestId('cal-prev').click();
    const id = (await page.locator('[data-state="free"]').last().getAttribute('data-testid')) ?? '';
    return id.replace('day-', '');
  }

  test('a client can move her visit to a day three weeks out, past the first ten days with free time', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR });
    await open(page, `/m/${token}/reschedule`);
    const target = await lastFreeDay(page);
    expect(Date.parse(target) - Date.now(), 'a day well beyond the old strip of ten').toBeGreaterThan(18 * 24 * 3_600_000);
    await page.getByTestId(`day-${target}`).click();
    const slot = page.locator('[data-testid^="slot-"]').first();
    await expect(slot).toBeVisible();
    const startsAt = ((await slot.getAttribute('data-testid')) ?? '').replace('slot-', '');
    await slot.click();
    await page.getByTestId('confirm-reschedule').click();
    await expect(page.getByTestId('done-text')).toBeVisible();
    expect((await mock.bookings(slug))[0]?.startsAt).toBe(new Date(startsAt).toISOString());
  });

  test('book again offers every day of its five weeks too', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: -3 * HOUR, status: 'completed' });
    await open(page, `/m/${token}/rebook`);
    const target = await lastFreeDay(page);
    expect(Date.parse(target) - Date.now()).toBeGreaterThan(25 * 24 * 3_600_000);
    await page.getByTestId(`day-${target}`).click();
    await page.locator('[data-testid^="slot-"]').first().click();
    await page.getByTestId('rebook').click();
    await expect(page.getByTestId('done-text')).toBeVisible();
  });
});

test.describe('the rules of the booking (D47)', () => {
  test('the management page states the rules that apply from the time of booking, worded from the booking\'s own policy', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    // The booking was made under a 48-hour window; her page today says 24. The booking keeps its own.
    const { token } = await mock.seed({ slug, startsInMinutes: 80 * HOUR, policy: { freeWindowHours: 48, clientCanReschedule: false, afterWindowCancel: 'message' } });
    await open(page, `/m/${token}`);
    const rules = page.getByTestId('booking-rules');
    await expect(rules).toBeVisible();
    await expect(rules).toContainText('These are the rules that apply to this booking, from the time you booked');
    await expect(rules).toContainText('48 hours');
    await expect(rules).not.toContainText('24 hours');
    await expect(rules).toContainText('message Maria');
    await expect(rules).not.toContainText(/missed|counts as/i);
  });
});

test.describe('cancelling (Cl-6)', () => {
  test('cancels for free with a reason, and offers to book another time @core', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR });
    await open(page, `/m/${token}`);
    await page.getByTestId('cancel').click();
    await expect(page.getByTestId('confirm-cancel')).toBeVisible();
    await expect(page.getByTestId('counts-warning')).toHaveCount(0);
    await page.getByTestId('reason').selectOption('conflict');
    await page.getByTestId('confirm-cancel').click();
    await expect(page.getByTestId('done-text')).toBeVisible();
    await expect(page.getByTestId('book-again')).toBeVisible();
    expect((await mock.bookings(slug))[0]?.status).toBe('cancelledByClient');
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('cancelled')).toBeVisible();
  });

  test('a late cancellation states only what the policy states: no claim that it counts as a missed appointment (D47)', async ({ page, mock, guard, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 5 * HOUR });
    await open(page, `/m/${token}/cancel`);
    await expect(page.getByTestId('confirm-cancel')).toBeVisible();
    await expect(page.getByTestId('counts-warning')).toHaveCount(0);
    expect(await mainText(page)).not.toMatch(/missed appointment|counts as/i);
    await page.getByTestId('confirm-cancel').click();
    await expect(page.getByTestId('done-text')).toBeVisible();
    // JOURNEY-15: nothing was counted, so the done line says nothing about it either.
    await expect(page.getByTestId('done-text')).not.toContainText(/counts/i);
    expect((await mock.bookings(slug))[0]?.status).toBe('cancelledByClient');
    // The page told the server it accepted the warning (API.md 5.12), with the request in the body.
    const cancel = guard.requests.find((request) => request.url.endsWith('/api/cancelBooking'));
    expect(JSON.parse(cancel?.body ?? '{}')).toMatchObject({ data: { token, acceptLateWarning: true } });
  });
});

test.describe('the booking changed while the page was open (WEB-18)', () => {
  test('cancelling a visit she already canceled goes back to Bk-9, which shows it as it is now', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token, bookingId } = await mock.seed({ slug, startsInMinutes: 50 * HOUR });
    await open(page, `/m/${token}/cancel`);
    await expect(page.getByTestId('confirm-cancel')).toBeVisible();
    await mock.setStatus(bookingId, 'cancelledByPro');
    await page.getByTestId('confirm-cancel').click();
    await expect(page).toHaveURL(new RegExp(`/m/${token}$`));
    await expect(page.getByTestId('changed')).toContainText('This appointment changed while the page was open.');
    await expect(page.getByTestId('cancelled')).toBeVisible();
    await expect(page.getByTestId('error')).toHaveCount(0);
  });

  test('"Yes, I will be there" on a visit she canceled reloads Bk-9 in place', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token, bookingId } = await mock.seed({ slug, startsInMinutes: 20 * HOUR });
    await open(page, `/m/${token}`);
    await mock.setStatus(bookingId, 'cancelledByPro');
    await page.getByTestId('attend-yes').click();
    await expect(page.getByTestId('changed')).toBeVisible();
    await expect(page.getByTestId('cancelled')).toBeVisible();
    await expect(page.getByTestId('attend')).toHaveCount(0);
  });
});

test.describe('a late cancellation that counts (JOURNEY-15)', () => {
  test('the booking that carries the rule warns before, on Bk-9 and on the done screen', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 5 * HOUR, noShow: { limit: 2, lateCancelCounts: true } });
    await open(page, `/m/${token}`);
    await expect(page.locator('main')).toContainText('counts as missed');
    await open(page, `/m/${token}/cancel`);
    const warning = page.getByTestId('counts-warning');
    await expect(warning).toContainText('This counts as a missed appointment.');
    await expect(warning).toContainText('up to 2 missed appointments');
    await page.getByTestId('confirm-cancel').click();
    await expect(page.getByTestId('done-text')).toContainText('This one counts as');
  });

  test('a rule with late cancellations left out warns of nothing', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const { token } = await mock.seed({ slug, startsInMinutes: 5 * HOUR, noShow: { limit: 2, lateCancelCounts: false } });
    await open(page, `/m/${token}/cancel`);
    await expect(page.getByTestId('confirm-cancel')).toBeVisible();
    await expect(page.getByTestId('counts-warning')).toHaveCount(0);
    await page.getByTestId('confirm-cancel').click();
    await expect(page.getByTestId('done-text')).not.toContainText(/counts/i);
  });
});

// The personal link arrives in a WhatsApp message or an Instagram chat and opens in that app's own browser, which
// often blocks storage (docs/10 section 8). The page must open on "Change or cancel" all the same. Real in-app
// browsers stay a human check (H8); this covers the user agents and the blocked storage.
const IN_APP_BROWSERS = [
  ['WhatsApp', 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 WhatsApp/25.20.80'],
  ['Instagram', 'Mozilla/5.0 (Linux; Android 14; SM-A145F) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/129.0.0.0 Mobile Safari/537.36 Instagram 350.0.0.37.97 Android'],
] as const;

for (const [app, userAgent] of IN_APP_BROWSERS) {
  test.describe(`the personal link opened inside ${app}`, () => {
    test.use({ userAgent });

    test('opens straight on "Change or cancel" with storage blocked', async ({ page, mock, slugFor }) => {
      await page.context().addInitScript(() => {
        for (const name of ['localStorage', 'sessionStorage'] as const) {
          Object.defineProperty(window, name, {
            get() {
              throw new DOMException('The operation is insecure.', 'SecurityError');
            },
          });
        }
      });
      const { token } = await mock.seed({ slug: slugFor('maria'), startsInMinutes: 50 * HOUR });
      await open(page, `/m/${token}`);
      const section = page.getByTestId('change-or-cancel');
      await expect(section.getByRole('heading', { level: 2 })).toHaveText(/change or cancel/i);
      await expect(section.getByTestId('reschedule')).toBeVisible();
      await expect(section.getByTestId('cancel')).toBeVisible();
      // It comes right after the booking itself, before anything else she might scroll past.
      const order = await page.evaluate(() => {
        const card = document.querySelector('[data-testid="booking-card"]');
        const change = document.querySelector('[data-testid="change-or-cancel"]');
        return card !== null && change !== null && Boolean(card.compareDocumentPosition(change) & Node.DOCUMENT_POSITION_FOLLOWING);
      });
      expect(order).toBe(true);
      await noHorizontalScroll(page);
    });
  });
}

test.describe('where she works (owner, 2026-10-11)', () => {
  test('a confirmed booking shows the address and both map links on its page; the public page does not', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria-place');
    const { token } = await mock.seed({ slug, startsInMinutes: 50 * HOUR });
    await open(page, `/m/${token}`);
    const place = page.getByTestId('place');
    await expect(place.getByTestId('place-lines')).toContainText('Rua Augusta 1200, sala 4');
    await expect(place.getByTestId('place-directions')).toContainText('interfone 4');
    await expect(place.getByTestId('map-apple')).toHaveAttribute('href', /^https:\/\/maps\.apple\.com\/\?address=Rua%20Augusta/);
    await expect(place.getByTestId('map-google')).toHaveAttribute('href', /^https:\/\/www\.google\.com\/maps\/search\/\?api=1&query=Rua%20Augusta/);
    await open(page, `/${slug}`);
    await expect(page.getByTestId('services')).toBeVisible();
    await expect(page.getByTestId('place')).toHaveCount(0);
  });

  test('a request still waiting for her does not see a confirmed-only address', async ({ page, mock, slugFor }) => {
    const { token } = await mock.seed({ slug: slugFor('maria-place'), startsInMinutes: 50 * HOUR, status: 'pendingApproval' });
    await open(page, `/m/${token}`);
    await expect(page.getByTestId('pending')).toBeVisible();
    await expect(page.getByTestId('place')).toHaveCount(0);
  });

  test('a public address is on the booking page', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria-place-public')}`);
    await expect(page.getByTestId('place')).toContainText('Rua Augusta 1200, sala 4');
  });
});
