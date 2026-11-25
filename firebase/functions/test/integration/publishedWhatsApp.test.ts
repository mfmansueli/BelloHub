import { beforeEach, describe, expect, it } from 'vitest';

import { publishProfile } from '../../src/owner/publishProfile.js';
import { getPublicPage } from '../../src/public/getPublicPage.js';
import { getBooking } from '../../src/token/getBooking.js';
import { asBooked, book } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { mariaProfile, ownerContext, seedProfessional } from '../support/seed.js';
import type { Professional } from '../support/seed.js';

// D62-1 end to end on the server: the "WhatsApp for clients" number she publishes from the app is the one every page
// that has a "Message <name>" button reads (the booking page and the client's own link), and a number she
// takes off is gone from all of them. The web side (the wa.me buttons) is web/test/e2e/whatsapp.spec.ts.
const env = createTestEnv();
let pro: Professional;

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  pro = await seedProfessional(env);
});

interface Pages {
  page: string | undefined;
  booking: string | undefined;
}

async function publishedNumbers(token: string): Promise<Pages> {
  const page = (await env.call(getPublicPage, { slug: pro.slug })) as { profile: { whatsappE164?: string } };
  const booking = (await env.call(getBooking, { token })) as { professional: { whatsappE164?: string } };
  return { page: page.profile.whatsappE164, booking: booking.professional.whatsappE164 };
}

describe('the published WhatsApp number (D62-1)', () => {
  it('reaches the booking page and the client\'s own link, and a number taken off leaves both', async () => {
    const { manageToken } = asBooked(await book(env, pro, { startsAt: '2026-10-03T13:00:00.000Z' }));

    await env.call(publishProfile, { profile: mariaProfile(pro.inboxKey, { whatsappE164: '+351912345678' }) }, ownerContext(pro.uid));
    expect(await publishedNumbers(manageToken)).toEqual({ page: '+351912345678', booking: '+351912345678' });

    const { whatsappE164: _none, ...withoutNumber } = mariaProfile(pro.inboxKey);
    await env.call(publishProfile, { profile: withoutNumber }, ownerContext(pro.uid));
    expect(await publishedNumbers(manageToken)).toEqual({ page: undefined, booking: undefined });
  });

  it('refuses a number that is not E.164, so the page never builds a dead wa.me link', async () => {
    await expect(env.call(publishProfile, { profile: mariaProfile(pro.inboxKey, { whatsappE164: '11 91234-5678' }) }, ownerContext(pro.uid)))
      .rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
  });
});
