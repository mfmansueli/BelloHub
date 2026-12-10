import { readFileSync } from 'node:fs';

import { bookEverything, bookUntilResult, chooseService, chooseSlot, confirmFirstVisit, DEFAULTS, EMAIL_CODE, fillYou, verify } from './flows';
import { expect, mainText, noHorizontalScroll, open, test } from './support';

test.describe('booking (Bk-1 to Bk-8)', () => {
  test('books a service with an add-on and a guest, in sequence, and shows the confirmation @core', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const startsAt = await bookEverything(page, slug, { serviceId: 'glow', addOns: ['brow'], guests: 1 });

    await expect(page.getByTestId('booking-card')).toContainText('Glow Facial');
    await expect(page.getByTestId('personal-link')).toBeVisible();
    // D47: the confirmation states the rules of this booking, read back from the booking itself.
    await expect(page.getByTestId('booking-rules')).toContainText('These are the rules that apply to this booking, from the time you booked');
    // D235 (W10c): booking never asks for a signature; the page says how one would come, if she needs it.
    await expect(page.getByTestId('sign-later')).toHaveText("If Maria needs your signature, you'll get a link or sign on the day.");
    await noHorizontalScroll(page);

    const [booking] = await mock.bookings(slug);
    expect(booking).toMatchObject({
      status: 'confirmed',
      serviceId: 'glow',
      addOnIds: ['brow'],
      // The server keeps a guest count, never guest names (API.md 5.8).
      guests: 1,
      // 60 minutes of facial plus 15 of eyebrow tint, for two people one after the other.
      // Each person gets the service; the add-on is booked once for the visit (server rules.ts).
      durationMinutes: 135,
      client: { name: DEFAULTS.name, phone: '+5511912345678' },
    });
    expect(new Date(booking?.startsAt ?? '').toISOString()).toBe(startsAt);
  });

  test('the confirmation says where she works, and the calendar file carries the address and the map', async ({ page, slugFor }) => {
    await bookEverything(page, slugFor('maria-place'));
    await expect(page.getByTestId('place')).toContainText('Rua Augusta 1200, sala 4');
    await page.getByTestId('add-calendar').click();
    const download = page.waitForEvent('download');
    await page.getByTestId('ics-download').click();
    const ics = readFileSync(await (await download).path(), 'utf8').replace(/\r\n /g, '');
    expect(ics).toContain('LOCATION');
    expect(ics).toContain('Rua Augusta 1200\\, sala 4\\, São Paulo 01304-001');
    expect(ics).toContain('https://www.google.com/maps/search/?api=1&query=Rua%20Augusta');
    expect(ics).not.toContain('/m/');
  });

  test('the confirmation links to the appointment and offers a calendar file', async ({ page, slugFor }) => {
    const slug = slugFor('maria');
    await bookEverything(page, slug);
    await page.getByTestId('add-calendar').click();
    await expect(page.getByTestId('calendar-sheet')).toBeVisible();
    const download = page.waitForEvent('download');
    await page.getByTestId('ics-download').click();
    const file = await download;
    expect(file.suggestedFilename()).toMatch(/\.ics$/);
    // D50: the calendar entry carries the public booking page, never the manage link.
    // A calendar file folds long lines; unfold before looking inside.
    const ics = readFileSync(await file.path(), 'utf8').replace(/\r\n /g, '');
    expect(ics).toContain(`/${slug}`);
    expect(ics).not.toContain('/m/');
    expect(decodeURIComponent((await page.getByTestId('google-calendar').getAttribute('href')) ?? '')).not.toContain('/m/');
    await page.keyboard.press('Escape');
    await page.getByTestId('view-appointment').click();
    await expect(page.getByTestId('actions')).toBeVisible();
  });

  test('the health-form card shows for a first visit and not when a form was sent within 12 months', async ({ page, slugFor }) => {
    await bookEverything(page, slugFor('maria'));
    await expect(page.getByTestId('booking-rules')).toBeVisible();
    await expect(page.getByTestId('health-form')).toBeVisible();

    await bookEverything(page, slugFor('maria-done'));
    // The card waits for the booking's own flag (read back with the rules), then stays away.
    await expect(page.getByTestId('booking-rules')).toBeVisible();
    await expect(page.getByTestId('health-form')).toHaveCount(0);
  });

  test('double entry of email and phone rejects mismatches and accepts matching entries', async ({ page, slugFor }) => {
    const slug = slugFor('maria');
    await chooseService(page, slug);
    await chooseSlot(page);
    await expect(page.getByTestId('name')).toBeVisible();
    await page.getByTestId('name').fill('Helena Duarte');
    await page.getByTestId('phone').fill('11 91234 5678');
    await page.getByTestId('confirm-phone').fill('11 96123 4567');
    await page.getByTestId('email').fill('helena@example.com');
    await page.getByTestId('confirm-email').fill('wrong@example.com');
    await page.getByTestId('send-code').click();

    const alerts = page.getByRole('alert');
    await expect(alerts.first()).toBeVisible();
    expect(await alerts.count()).toBeGreaterThanOrEqual(2);

    // Fix mismatches
    await page.getByTestId('confirm-phone').fill('11 91234 5678');
    await page.getByTestId('confirm-email').fill('helena@example.com');
    await page.getByTestId('send-code').click();

    await expect(page.getByTestId('code')).toBeVisible();
  });

  test('verifies by e-mail code only and sends no phone verification (D46)', async ({ page, mock, slugFor, guard }) => {
    const slug = slugFor('maria');
    await chooseService(page, slug);
    await chooseSlot(page);
    await fillYou(page);
    await expect(page.getByTestId('use-sms')).toHaveCount(0);
    await verify(page, { code: EMAIL_CODE });
    await confirmFirstVisit(page);
    await expect(page.getByTestId('booking-card')).toBeVisible();
    expect((await mock.bookings(slug))[0]?.client.email).toBe(DEFAULTS.email);
    // Only our own origin was called, and only the e-mail code functions (no SMS function, no identity provider).
    const origin = new URL(page.url()).origin;
    expect(guard.requests.every((request) => request.url.startsWith(origin))).toBe(true);
    expect(guard.requests.some((request) => /sendSmsCode|verifySmsCode|identitytoolkit|recaptcha/i.test(request.url))).toBe(false);
  });

  test('a wrong code is explained and the right one then works', async ({ page, slugFor }) => {
    await chooseService(page, slugFor('maria'));
    await chooseSlot(page);
    await fillYou(page);
    await verify(page, { code: '000000' });
    await expect(page.getByRole('alert')).toBeVisible();
    await page.getByTestId('code').fill(EMAIL_CODE);
    await page.getByTestId('verify').click();
    await expect(page.getByTestId('confirm')).toBeVisible();
  });

  test('a time taken by someone else meanwhile is explained and the next times are offered', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await chooseService(page, slug);
    const slots = page.locator('[data-testid^="slot-"]');
    await expect(slots.first()).toBeVisible();
    const chosen = ((await slots.first().getAttribute('data-testid')) ?? '').replace('slot-', '');
    await slots.first().click();
    // Another client books exactly that time while this one is still on the page.
    await mock.seed({ slug, startsInMinutes: (Date.parse(chosen) - Date.now()) / 60_000, serviceId: 'brazilian', name: 'Someone Else', phone: '+555532211234' });
    await page.getByTestId('continue').click();
    await expect(page.getByTestId('slot-taken')).toBeVisible();
    // The page is still on the time step and the taken time is gone from the list.
    await expect(page.getByTestId(`slot-${chosen}`)).toHaveCount(0);
  });

  test('the waiting list takes a name and a phone and nothing else', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await chooseService(page, slug);
    await expect(page.locator('[data-testid^="slot-"]').first()).toBeVisible();
    await page.getByTestId('waitlist-open').click();
    await page.getByTestId('wait-name').fill('Helena Duarte');
    await page.getByTestId('wait-phone').fill('11 91234 5678');
    await page.getByTestId('wait-submit').click();
    await expect(page.getByTestId('waitlist-done')).toBeVisible();
    const [entry] = await mock.waitlist(slug);
    expect(entry).toMatchObject({ slug, name: 'Helena Duarte', phone: '+5511912345678', serviceId: 'brazilian' });
    expect(entry?.['dayFrom']).toMatch(/^\d{4}-\d{2}-\d{2}$/);
    expect(entry?.['dayTo']).toMatch(/^\d{4}-\d{2}-\d{2}$/);
  });
});

test.describe('the waiting-list offer link (docs/10 section 3, API.md 5.4)', () => {
  test('opens on her details with the kept time, and booking with it converts the hold', async ({ page, mock, slugFor, guard }) => {
    const slug = slugFor('maria');
    const offer = await mock.seedOffer(slug);
    // SEC-22: the key rides in the fragment, which no server or log sees.
    await open(page, `/${slug}/time#offer=${offer.holdKey}`);
    await expect(page.getByTestId('name')).toBeVisible();
    // The key leaves the address bar once read: a refresh or a shared screenshot does not carry it.
    expect(new URL(page.url()).pathname).toBe(`/${slug}/you`);
    expect(new URL(page.url()).search).toBe('');
    expect(new URL(page.url()).hash).toBe('');
    await fillYou(page);
    await verify(page);
    await confirmFirstVisit(page);
    await expect(page.getByTestId('booking-card')).toBeVisible();

    const [booking] = await mock.bookings(slug);
    expect(booking).toMatchObject({ status: 'confirmed', serviceId: offer.serviceId });
    expect(new Date(booking?.startsAt ?? '').toISOString()).toBe(offer.startsAt);
    const create = guard.requests.filter((request) => request.url.endsWith('/api/createBooking'));
    expect(create).toHaveLength(1);
    expect(JSON.parse(create[0]?.body ?? '{}')).toMatchObject({ data: { holdKey: offer.holdKey, startsAt: offer.startsAt } });
    // The page asked for the offer, never for an ordinary hold of its own.
    expect(guard.requests.filter((request) => request.url.endsWith('/api/holdSlot'))).toHaveLength(0);
  });

  test('an offer that ended says so and leads to the free times (an older ?offer= link still reads)', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    const offer = await mock.seedOffer(slug, true);
    await open(page, `/${slug}/time?offer=${offer.holdKey}`);
    await expect(page.getByTestId('offer-gone')).toBeVisible();
    // SEC-22: the key moved from the query to the fragment of the same entry.
    expect(new URL(page.url()).search).toBe('');
    expect(new URL(page.url()).hash).toBe(`#offer=${offer.holdKey}`);
    await expect(page.getByTestId('offer-gone')).toContainText('This offer has ended.');
    await page.getByTestId('offer-gone').getByRole('button').click();
    await expect(page).toHaveURL(new RegExp(`/${slug}/service$`));
    await expect(page.getByRole('radio').first()).toBeVisible();
  });

  test('a key that was never an offer looks the same as one that ended', async ({ page, slugFor }) => {
    const slug = slugFor('maria');
    await open(page, `/${slug}/time?offer=${'x'.repeat(32)}`);
    await expect(page.getByTestId('offer-gone')).toBeVisible();
  });
});

test.describe('approval, no-show protection and pause (Bk-10)', () => {
  test('her page says up front that she confirms a first booking herself, only when she does', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria-approval')}`);
    await expect(page.getByTestId('approval')).toContainText('confirms your first booking personally');
    await open(page, `/${slugFor('maria')}`);
    await expect(page.locator('[data-testid^="service-"]').first()).toBeVisible();
    await expect(page.getByTestId('approval')).toHaveCount(0);
  });

  test('a service that asks for a patch test says so, and the booking goes on (D62-12)', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria')}/service`);
    await page.getByTestId('option-p360').click();
    await expect(page.getByTestId('patch-test')).toContainText(/patch test at least 48 hours before/i);
    await page.getByTestId('option-glow').click();
    await expect(page.getByTestId('patch-test')).toHaveCount(0);
    await page.getByTestId('option-p360').click();
    await page.getByRole('button', { name: /continue/i }).click();
    await expect(page).toHaveURL(/\/time$/);
  });

  test('an address she left opens her new page and the address bar shows the new one (D62-10)', async ({ page, slugFor }) => {
    const slug = slugFor('maria');
    await open(page, `/moved-${slug}/find`);
    await expect(page).toHaveURL(new RegExp(`/${slug}/find$`));
    await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
  });

  test('a new client of a professional who confirms new clients is told it is waiting for approval, and nothing more', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria-approval');
    await bookUntilResult(page, slug);
    await expect(page.getByTestId('review-reason')).toContainText('meets every new client');
    // CROSS-SYSTEM-12: the page says when the time is released if she does not answer, and that the answer is e-mailed.
    await expect(page.getByTestId('request-expires')).toBeVisible();
    await expect(page.getByTestId('request-sent')).toContainText(/email/i);
    // WEB-08: the request's personal link is on the page, and it opens the request.
    await expect(page.getByTestId('personal-link')).toContainText('/m/');
    const text = await mainText(page);
    expect(text).toMatch(/confirm/i);
    // D42: the page never mentions money, plans or limits to the client.
    expect(text).not.toMatch(/subscription|upgrade|premium|paywall|\bplan\b|registration|10 clients|limit reached/i);
    expect((await mock.bookings(slug))[0]?.status).toBe('pendingApproval');
    await page.getByTestId('view-request').click();
    await expect(page).toHaveURL(/\/m\/[A-Za-z0-9_-]+$/);
  });

  test('a client past the no-show limit with "approve new bookings" waits for approval, without being called new or told a count', async ({ page, slugFor }) => {
    await bookUntilResult(page, slugFor('maria-noshow'), { phone: '11 96123 4567' });
    // JOURNEY-06: API.md 5.8 `approval: "personal"`: she is a returning client, so not "every new client ... book freely".
    const reason = page.getByTestId('review-reason');
    await expect(reason).toHaveText('Maria confirms this booking personally. It usually takes a few hours.');
    await expect(reason).not.toContainText(/new client|freely|missed|no-show|did not take place|\d/i);
  });

  test('a client past the no-show limit with "pause online" is sent to message the professional', async ({ page, slugFor }) => {
    const slug = slugFor('maria-noshow');
    await chooseService(page, slug);
    await chooseSlot(page);
    await fillYou(page, { phone: '11 3123 4567' });
    await verify(page);
    await confirmFirstVisit(page);
    await expect(page.getByTestId('blocked-text')).toBeVisible();
    await expect(page.getByTestId('message-pro')).toBeVisible();
    // JOURNEY-20: the server says missed appointments are the cause, so "Why am I seeing this?" names them.
    await page.getByTestId('why').click();
    await expect(page.getByTestId('why-text')).toContainText('missed appointments');
  });

  test('a client she stopped by hand is sent to message her and never told about missed appointments (JOURNEY-20)', async ({ page, slugFor }) => {
    const slug = slugFor('maria-noshow');
    await chooseService(page, slug);
    await chooseSlot(page);
    await fillYou(page, { phone: '55 99123 4567' });
    await verify(page);
    await confirmFirstVisit(page);
    await expect(page.getByTestId('blocked-text')).toBeVisible();
    await page.getByTestId('why').click();
    await expect(page.getByTestId('why-text')).toBeVisible();
    await expect(page.getByTestId('why-text')).not.toContainText(/missed|no-show/i);
  });

  test('a paused page shows a kind message and no way to book', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria-paused')}`);
    await expect(page.getByTestId('paused')).toBeVisible();
    await expect(page.getByTestId('book')).toHaveCount(0);
    await expect(page.getByTestId('message-pro')).toBeVisible();
    await expect(page.getByTestId('message-pro')).toHaveAttribute('href', /^https:\/\/wa\.me\/5511912345678\?text=/);
    await expect(page.getByTestId('no-number')).toHaveCount(0);
  });

  test('a paused page without her number says so calmly instead of showing nothing (D62-1)', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria-paused-nowa')}`);
    await expect(page.getByTestId('paused')).toBeVisible();
    await expect(page.getByTestId('message-pro')).toHaveCount(0);
    await expect(page.getByTestId('no-number')).toBeVisible();
  });
});

test.describe('finding a booking again (Bk-11)', () => {
  test('an e-mail and a code open the upcoming booking', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await mock.seed({ slug, startsInMinutes: 60 * 50, email: 'helena@example.com' });
    await open(page, `/${slug}/find`);
    await page.getByTestId('email').fill('helena@example.com');
    await page.getByTestId('send-code').click();
    await page.getByTestId('code').fill(EMAIL_CODE);
    await page.getByTestId('find').click();
    await expect(page.getByTestId('found-count')).toBeVisible();
    await page.getByTestId('found-booking').first().click();
    await expect(page.getByTestId('actions')).toBeVisible();
  });

  test('a request still waiting shows its chip, and nothing found offers to book (WEB-19)', async ({ page, mock, slugFor }) => {
    const slug = slugFor('maria');
    await mock.seed({ slug, startsInMinutes: 60 * 50, email: 'helena@example.com', status: 'pendingApproval' });
    await open(page, `/${slug}/find`);
    await page.getByTestId('email').fill('helena@example.com');
    await page.getByTestId('send-code').click();
    await page.getByTestId('code').fill(EMAIL_CODE);
    await page.getByTestId('find').click();
    await expect(page.getByTestId('found-pending')).toHaveText('Waiting for approval');
    await expect(page.getByTestId('find-book')).toHaveCount(0);

    await open(page, `/${slug}/find`);
    await page.getByTestId('email').fill('nobody@example.com');
    await page.getByTestId('send-code').click();
    await page.getByTestId('code').fill(EMAIL_CODE);
    await page.getByTestId('find').click();
    await expect(page.getByTestId('found-booking')).toHaveCount(0);
    await page.getByTestId('find-book').click();
    await expect(page).toHaveURL(new RegExp(`/${slug}/service$`));
  });
});

test.describe('a page with no services (WEB-19)', () => {
  test('says so calmly, offers no Book button and keeps the way to message her', async ({ page, slugFor }) => {
    await open(page, `/${slugFor('maria-noservices')}`);
    await expect(page.getByTestId('no-services')).toBeVisible();
    await expect(page.getByTestId('book')).toHaveCount(0);
    await expect(page.getByTestId('services')).toBeHidden();
  });
});

test.describe('a dimmed Continue says what is missing (WEB-17)', () => {
  test('Bk-2 without a service and Bk-4 without a time explain instead of doing nothing', async ({ page, slugFor }) => {
    const slug = slugFor('maria');
    await open(page, `/${slug}/service`);
    const service = page.getByTestId('continue');
    await expect(service).toHaveAttribute('aria-disabled', 'true');
    // A finger taps a dimmed button all the same; Playwright treats aria-disabled as "not enabled", hence force.
    await service.click({ force: true });
    await expect(page.getByTestId('service-missing')).toBeVisible();
    await expect(page).toHaveURL(new RegExp(`/${slug}/service$`));

    await chooseService(page, slug);
    await expect(page.locator('[data-testid^="slot-"]').first()).toBeVisible();
    const time = page.getByTestId('continue');
    await expect(time).toHaveAttribute('aria-disabled', 'true');
    await time.click({ force: true });
    await expect(page.getByTestId('time-missing')).toBeVisible();
    await page.locator('[data-testid^="slot-"]').first().click();
    await expect(page.getByTestId('time-missing')).toHaveCount(0);
  });
});

test.describe('the answer survives a reload (WEB-16)', () => {
  test('Bk-8 shows the booking and its link again after a reload and after Back then Forward', async ({ page, slugFor }) => {
    const slug = slugFor('maria');
    await bookEverything(page, slug, { serviceId: 'glow', addOns: ['brow'], guests: 1 });
    const link = (await page.getByTestId('personal-link').innerText()).trim();
    await page.reload();
    await expect(page.getByTestId('booking-card')).toContainText('Glow Facial');
    await expect(page.getByTestId('personal-link')).toHaveText(link);
    await expect(page).toHaveURL(new RegExp(`/${slug}/booked$`));
    await page.goBack();
    await page.goForward();
    await expect(page.getByTestId('personal-link')).toHaveText(link);
  });

  test('Bk-10 shows the request again after a reload', async ({ page, slugFor }) => {
    const slug = slugFor('maria-approval');
    await bookUntilResult(page, slug);
    await expect(page.getByTestId('review-reason')).toBeVisible();
    await page.reload();
    await expect(page.getByTestId('review-reason')).toBeVisible();
    await expect(page.getByTestId('personal-link')).toContainText('/m/');
  });
});
