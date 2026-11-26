// SV-05: the waiting-list leg against the real functions. A client joins Maria's waiting list, Maria offers her a time
// from the app (offerWaitlistSlot, her emulator ID token from firebase/functions/scripts/seed.ts), and the client books
// it from the link `/{slug}/time?offer=<holdKey>`: a confirmed booking with origin "waitlist", and the entry booked.

import { readFileSync } from 'node:fs';

import { dateKeyIn, expect, open, test } from './support';

const SLUG = 'maria';
const ZONE = 'America/Sao_Paulo';
const EMAIL_CODE = '123456';
const DAY = 86_400_000;
const CLIENT = { name: 'Clara Nunes', phone: '+5511943210987', national: '11 94321 0987', email: 'clara@example.com' } as const;
const FUNCTIONS = process.env['E2E_FUNCTIONS_BASE'] ?? '';
const TOKEN_FILE = process.env['E2E_OWNER_TOKEN_FILE'] ?? '';

async function call(url: string, data: unknown, idToken?: string): Promise<Record<string, unknown>> {
  const response = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', ...(idToken === undefined ? {} : { Authorization: `Bearer ${idToken}` }) },
    body: JSON.stringify({ data }),
  });
  const body = (await response.json()) as { result?: Record<string, unknown>; error?: { message?: string } };
  expect(response.ok, `${url} -> ${response.status} ${body.error?.message ?? ''}`).toBe(true);
  return body.result ?? {};
}

test('a client on the waiting list books the time Maria offers her, from the link', async ({ page, store, baseURL }) => {
  test.skip(FUNCTIONS === '' || TOKEN_FILE === '', 'needs scripts/e2e-local.sh (the owner token and the functions address)');
  const ownerToken = readFileSync(TOKEN_FILE, 'utf8').trim();
  const api = (name: string, data: unknown): Promise<Record<string, unknown>> => call(`${baseURL ?? ''}/api/${name}`, data);

  const page0 = await api('getPublicPage', { slug: SLUG });
  const serviceId = ((page0['profile'] as { services: { id: string }[] }).services[0] ?? { id: '' }).id;
  // A day far from the other stories' times, with a free time on it.
  let day = '';
  let startsAt = '';
  for (let offset = 10; offset <= 20 && startsAt === ''; offset += 1) {
    day = dateKeyIn(ZONE, Date.now() + offset * DAY);
    const slots = await api('getSlots', { slug: SLUG, serviceId, from: day, to: day });
    startsAt = (slots['days'] as { slots: string[] }[]).flatMap((entry) => entry.slots)[0] ?? '';
  }
  expect(startsAt).not.toBe('');

  await api('joinWaitlist', { slug: SLUG, serviceId, name: CLIENT.name, phone: CLIENT.phone, locale: 'en', dayFrom: day, dayTo: day });
  const entry = (await store.list('waitlist')).find((item) => item.data['name'] === CLIENT.name);
  expect(entry?.data['status']).toBe('waiting');

  const offer = await call(`${FUNCTIONS}/offerWaitlistSlot`, { waitlistId: entry?.id, serviceId, startsAt }, ownerToken);
  expect(offer['status']).toBe('offered');

  await open(page, `/${SLUG}/time?offer=${String(offer['holdKey'])}`);
  await expect(page.getByTestId('name')).toBeVisible();
  await page.getByTestId('name').fill(CLIENT.name);
  await page.getByTestId('phone').fill(CLIENT.national);
  if (await page.getByTestId('confirm-phone').isVisible()) await page.getByTestId('confirm-phone').fill(CLIENT.national);
  await page.getByTestId('email').fill(CLIENT.email);
  if (await page.getByTestId('confirm-email').isVisible()) await page.getByTestId('confirm-email').fill(CLIENT.email);
  await page.getByTestId('send-code').click();
  // The countdown starts when the server answered: only then does the code exist (a person cannot be faster).
  await expect(page.getByTestId('resend-timer')).toBeVisible();
  await page.getByTestId('code').fill(EMAIL_CODE);
  await page.getByTestId('verify').click();
  await page.getByTestId('confirm').click();
  await expect(page.getByTestId('booking-card')).toBeVisible();

  const booking = (await store.bookings()).find((item) => (item.data['client'] as { email?: string } | undefined)?.email === CLIENT.email);
  expect(booking?.data).toMatchObject({ status: 'confirmed', origin: 'waitlist', startsAt });
  expect((await store.list('waitlist')).find((item) => item.id === entry?.id)?.data['status']).toBe('booked');
});
