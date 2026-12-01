import { randomUUID } from 'node:crypto';

import { beforeEach, describe, expect, it } from 'vitest';

import type { PublicProfileInput } from '../../src/contracts/profile.js';
import { handleIcs } from '../../src/http/icsHandler.js';
import type { PublicProfileDoc } from '../../src/lib/docs.js';
import { refs } from '../../src/lib/store.js';
import { publishProfile } from '../../src/owner/publishProfile.js';
import { getPublicPage } from '../../src/public/getPublicPage.js';
import { getBooking } from '../../src/token/getBooking.js';
import { rebook } from '../../src/token/rebook.js';
import { ANA, BIA, asBooked, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { mariaProfile, ownerContext, seedProfessional } from '../support/seed.js';
import type { Professional } from '../support/seed.js';

// D116 (HOME-1, lite): she publishes where she sees clients; a home visit is a fact on the booking, never an address.
const env = createTestEnv();
let pro: Professional;
const who = () => ownerContext(pro.uid);

const LOCATION = {
  lines: ['Rua Augusta 1200', 'São Paulo 01304-001'],
  maps: {
    apple: 'https://maps.apple.com/?address=Rua%20Augusta%201200',
    google: 'https://www.google.com/maps/search/?api=1&query=Rua%20Augusta%201200'
  }
};

async function publish(overrides: Partial<PublicProfileInput> = {}, location?: PublicProfileInput['location']): Promise<void> {
  await env.call(publishProfile, { profile: { ...mariaProfile(pro.inboxKey, overrides), ...(location ? { location } : {}) } }, who());
}

async function page(): Promise<PublicProfileDoc> {
  return (await refs(env.deps.db).profile(pro.slug).get()).data() as PublicProfileDoc;
}

async function served(): Promise<Record<string, unknown>> {
  return ((await env.call(getPublicPage, { slug: pro.slug })) as { profile: Record<string, unknown> }).profile;
}

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  env.mail.sent.length = 0;
  pro = await seedProfessional(env);
});

describe('publishing where she sees clients', () => {
  it('stores the mode, the area and the city on the public page and serves them', async () => {
    await publish({ visitMode: 'both', serviceArea: '  Zona Sul e Centro ', city: 'São Paulo' });

    expect(await page()).toMatchObject({ visitMode: 'both', serviceArea: 'Zona Sul e Centro', city: 'São Paulo' });
    expect(await served()).toMatchObject({ visitMode: 'both', serviceArea: 'Zona Sul e Centro', city: 'São Paulo' });
  });

  it('a page with no mode reads as studio: nothing is added for pages published before D116', async () => {
    await publish();

    const profile = await served();
    expect(profile).not.toHaveProperty('visitMode');
    expect(profile).not.toHaveProperty('serviceArea');
  });

  it('drops the area on a studio page, and a blank city or area is absent', async () => {
    await publish({ visitMode: 'studio', serviceArea: 'Zona Sul' });
    expect(await page()).not.toHaveProperty('serviceArea');

    await publish({ visitMode: 'clientHomes', serviceArea: '   ', city: '' });
    const stored = await page();
    expect(stored.visitMode).toBe('clientHomes');
    expect(stored).not.toHaveProperty('serviceArea');
    expect(stored).not.toHaveProperty('city');
  });

  it('refuses an unknown mode, an area or a city over 80 characters, and any field it does not know', async () => {
    await expect(publish({ visitMode: 'salon' as never })).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    await expect(publish({ visitMode: 'both', serviceArea: 'a'.repeat(81) })).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    await expect(publish({ city: 'c'.repeat(81) })).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    await expect(publish({ clientAddress: 'Rua X' } as never)).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
  });
});

describe('booking a home visit', () => {
  it('a clientHomes page makes every booking a home visit, whatever the page sent', async () => {
    await publish({ visitMode: 'clientHomes', serviceArea: 'Zona Sul' });

    const absent = asBooked(await book(env, pro));
    const refused = asBooked(await book(env, pro, { client: BIA, atClientHome: false, startsAt: '2026-10-02T17:00:00.000Z' }));

    expect(absent.atClientHome).toBe(true);
    expect(refused.atClientHome).toBe(true);
    expect((await bookingDoc(env, absent.bookingId)).atClientHome).toBe(true);
    expect((await bookingDoc(env, refused.bookingId)).atClientHome).toBe(true);
  });

  it('a both page takes the client\'s choice; absent or false is at her place', async () => {
    await publish({ visitMode: 'both' });

    const home = asBooked(await book(env, pro, { atClientHome: true }));
    const studio = asBooked(await book(env, pro, { client: BIA, atClientHome: false, startsAt: '2026-10-02T17:00:00.000Z' }));
    const unsaid = asBooked(await book(env, pro, { client: { ...ANA, phone: '+5511912345678' }, startsAt: '2026-10-02T19:00:00.000Z' }));

    expect(home.atClientHome).toBe(true);
    expect((await bookingDoc(env, home.bookingId)).atClientHome).toBe(true);
    for (const booked of [studio, unsaid]) {
      expect(booked).not.toHaveProperty('atClientHome');
      expect(await bookingDoc(env, booked.bookingId)).not.toHaveProperty('atClientHome');
    }
  });

  it('a studio page, or one with no mode, refuses a home visit and books nothing', async () => {
    await publish({ visitMode: 'studio' });
    await expect(book(env, pro, { atClientHome: true })).rejects.toMatchObject({ code: 'INVALID_ARGUMENT', details: { fields: ['atClientHome'] } });

    await publish();
    await expect(book(env, pro, { atClientHome: true })).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    expect((await refs(env.deps.db).bookings().where('ownerUid', '==', pro.uid).get()).size).toBe(0);

    const atHerPlace = asBooked(await book(env, pro, { atClientHome: false }));
    expect(await bookingDoc(env, atHerPlace.bookingId)).not.toHaveProperty('atClientHome');
  });

  it('refuses an address sent with the booking: the request is closed', async () => {
    await publish({ visitMode: 'clientHomes' });
    const input = {
      slug: pro.slug, serviceId: mariaProfile(pro.inboxKey).services[0]?.id, startsAt: '2026-10-02T13:00:00.000Z',
      client: { name: 'Ana Costa', phone: ANA.phone, locale: 'pt-BR' }, address: 'Rua das Flores 10',
      verification: { method: 'phone', idToken: env.phoneToken(ANA.phone) }, idempotencyKey: randomUUID()
    };
    const { createBooking } = await import('../../src/public/createBooking.js');
    await expect(env.call(createBooking, input)).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
  });

  it('stores no address with a home visit: only the fact', async () => {
    await publish({ visitMode: 'clientHomes' }, { ...LOCATION, visibility: 'public' });
    const booked = asBooked(await book(env, pro));

    const stored = JSON.stringify(await bookingDoc(env, booked.bookingId));
    expect(stored).not.toMatch(/address|location|Rua Augusta|lines/i);
  });

  it('a retry that changes the place is a conflict, the same retry is the same booking', async () => {
    await publish({ visitMode: 'both' });
    const idempotencyKey = randomUUID();
    const first = asBooked(await book(env, pro, { atClientHome: true, idempotencyKey }));

    const again = asBooked(await book(env, pro, { atClientHome: true, idempotencyKey }));
    expect(again.bookingId).toBe(first.bookingId);
    expect(again.atClientHome).toBe(true);
    await expect(book(env, pro, { atClientHome: false, idempotencyKey })).rejects.toMatchObject({ code: 'CONFLICT' });
  });
});

describe('what the client is told about a home visit', () => {
  it('the manage page says it is a home visit and never shows her address, even a public one', async () => {
    await publish({ visitMode: 'both' }, { ...LOCATION, visibility: 'public' });
    const home = asBooked(await book(env, pro, { atClientHome: true }));
    const studio = asBooked(await book(env, pro, { client: BIA, startsAt: '2026-10-02T17:00:00.000Z' }));

    const homePage = (await env.call(getBooking, { token: home.manageToken })) as Record<string, unknown>;
    expect(homePage.atClientHome).toBe(true);
    expect(homePage).not.toHaveProperty('location');
    const studioPage = (await env.call(getBooking, { token: studio.manageToken })) as Record<string, unknown>;
    expect(studioPage).not.toHaveProperty('atClientHome');
    expect(studioPage.location).toEqual(LOCATION);
  });

  it('the calendar file of a home visit has no LOCATION, not even the city', async () => {
    await publish({ visitMode: 'clientHomes', city: 'São Paulo' }, { ...LOCATION, visibility: 'public' });
    const booked = asBooked(await book(env, pro));

    const ics = await handleIcs(env.deps, { token: booked.manageToken }, 'ip-hash');
    expect(ics.status).toBe(200);
    expect(ics.body).not.toContain('LOCATION');
    expect(ics.body).not.toContain('Rua Augusta');
  });

  it('the confirmation e-mail says she will message for the address, on WhatsApp only when her page has a number', async () => {
    await publish({ visitMode: 'clientHomes' }, { ...LOCATION, visibility: 'confirmed' });
    asBooked(await book(env, pro, { client: { ...ANA, email: 'ana@example.com' } }));
    await publish({ visitMode: 'clientHomes', whatsappE164: undefined }, { ...LOCATION, visibility: 'confirmed' });
    asBooked(await book(env, pro, { client: { ...BIA, email: 'bia@example.com' }, startsAt: '2026-10-02T17:00:00.000Z' }));

    const { emailLabelsFor } = await import('../../src/messaging/emailTemplates.js');
    const labels = emailLabelsFor('pt-BR');
    const [withNumber, without] = env.mail.sent;
    expect(withNumber?.text).toContain(labels.homeVisit.replace('{professional}', 'Maria Souza'));
    expect(without?.text).toContain(labels.homeVisitNoWhatsApp.replace('{professional}', 'Maria Souza'));
    for (const mail of [withNumber, without]) {
      expect(mail?.text).not.toContain('Rua Augusta');
      expect(mail?.html).not.toMatch(/maps\.apple|google\.com\/maps/);
    }
  });
});

describe('Book again', () => {
  it('repeats a home visit while the page offers it, and drops it once she works only at her place', async () => {
    await publish({ visitMode: 'both' });
    const first = asBooked(await book(env, pro, { atClientHome: true }));

    const again = asBooked((await env.call(rebook, { token: first.manageToken, startsAt: '2026-10-03T17:00:00.000Z', idempotencyKey: randomUUID() })) as never);
    expect(again.atClientHome).toBe(true);

    await publish({ visitMode: 'studio' });
    const later = asBooked((await env.call(rebook, { token: first.manageToken, startsAt: '2026-10-03T19:00:00.000Z', idempotencyKey: randomUUID() })) as never);
    expect(later).not.toHaveProperty('atClientHome');
    expect(await bookingDoc(env, later.bookingId)).not.toHaveProperty('atClientHome');
  });
});
