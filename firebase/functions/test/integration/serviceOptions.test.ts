import { beforeEach, describe, expect, it } from 'vitest';

import type { PublicProfileInput } from '../../src/contracts/profile.js';
import type { HoldDoc, PublicProfileDoc } from '../../src/lib/docs.js';
import { refs } from '../../src/lib/store.js';
import { offerWaitlistSlot } from '../../src/owner/offerWaitlistSlot.js';
import { publishProfile } from '../../src/owner/publishProfile.js';
import { registerManualBooking } from '../../src/owner/registerManualBooking.js';
import { suggestBookingTime } from '../../src/owner/suggestBookingTime.js';
import { updateBookingByOwner } from '../../src/owner/updateBookingByOwner.js';
import { getHold } from '../../src/public/getHold.js';
import { getPublicPage } from '../../src/public/getPublicPage.js';
import { getSlots } from '../../src/public/getSlots.js';
import { holdSlot } from '../../src/public/holdSlot.js';
import { joinWaitlist } from '../../src/public/joinWaitlist.js';
import { getBooking } from '../../src/token/getBooking.js';
import { rebook } from '../../src/token/rebook.js';
import { ANA, BIA, asBooked, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { FRIDAY_10, SERVICE, mariaProfile, ownerContext, seedProfessional } from '../support/seed.js';
import type { Professional } from '../support/seed.js';

// D183 (options inside a service) and D184 (packages): the page names options by id; the server alone works out the
// composed name, the length and the price from what she published, and a client that sends no options books a service
// without options exactly as before.
const env = createTestEnv();
let pro: Professional;
const owner = () => ownerContext(pro.uid);

const LASER = '44444444-4444-4444-8444-444444444444';
const MASSAGE = '55555555-5555-4555-8555-555555555555';
const PACKAGE = '66666666-6666-4666-8666-666666666666';
const OPTION = {
  underarm: '0a000000-0000-4000-8000-000000000001',
  upperLip: '0a000000-0000-4000-8000-000000000002',
  legs: '0a000000-0000-4000-8000-000000000003',
  sixty: '0b000000-0000-4000-8000-000000000001',
  ninety: '0b000000-0000-4000-8000-000000000002'
} as const;

function services(): PublicProfileInput['services'] {
  return [
    ...mariaProfile(pro.inboxKey).services,
    {
      id: LASER, name: 'Laser hair removal', category: 'Hair removal', durationMinutes: 10,
      price: { display: 'startingFrom', amount: 40 }, optionChoice: 'oneOrMore',
      options: [
        { id: OPTION.underarm, name: 'Underarm', minutes: 10, price: 40 },
        { id: OPTION.upperLip, name: 'Upper lip', minutes: 15, price: 60 },
        { id: OPTION.legs, name: 'Legs', minutes: 40 }
      ]
    },
    {
      id: MASSAGE, name: 'Massage', category: 'Body', durationMinutes: 60,
      options: [{ id: OPTION.sixty, name: '60 min', minutes: 60, price: 150 }, { id: OPTION.ninety, name: '90 min', minutes: 90, price: 200 }]
    },
    {
      id: PACKAGE, name: '10 drainages', category: 'Body', durationMinutes: 60, price: { display: 'show', amount: 1200 },
      kind: 'package', package: { serviceId: SERVICE.glowFacial, sessions: 10, intervalWeeks: 1 }
    }
  ];
}

async function publish(overrides: Partial<PublicProfileInput> = {}): Promise<void> {
  await env.call(publishProfile, { profile: mariaProfile(pro.inboxKey, { services: services(), categoryOrder: ['Body', 'Hair removal'], ...overrides }) }, owner());
}

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  env.mail.sent.length = 0;
  pro = await seedProfessional(env);
  await publish();
});

describe('publishing options, packages and the category order', () => {
  it('stores them on the page and serves them as published', async () => {
    const page = ((await env.call(getPublicPage, { slug: pro.slug })) as { profile: PublicProfileDoc }).profile;
    expect(page.categoryOrder).toEqual(['Body', 'Hair removal']);
    expect(page.services.find((service) => service.id === LASER)).toMatchObject({ optionChoice: 'oneOrMore', options: [{ name: 'Underarm' }, { name: 'Upper lip' }, { name: 'Legs' }] });
    expect(page.services.find((service) => service.id === PACKAGE)).toMatchObject({ kind: 'package', package: { sessions: 10, intervalWeeks: 1 } });
  });

  it('refuses more than 20 options, two options with one id, and a package without its terms (or terms on a service)', async () => {
    const many = Array.from({ length: 21 }, (_, index) => ({ id: `0c000000-0000-4000-8000-${String(index).padStart(12, '0')}`, name: `Area ${index}`, minutes: 10 }));
    const withOptions = (options: { id: string; name: string; minutes: number }[]) =>
      publish({ services: [{ id: LASER, name: 'Laser', durationMinutes: 10, options }] });
    await expect(withOptions(many)).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    await expect(withOptions([{ id: OPTION.underarm, name: 'A', minutes: 10 }, { id: OPTION.underarm, name: 'B', minutes: 10 }])).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    await expect(publish({ services: [{ id: PACKAGE, name: 'Pack', durationMinutes: 60, kind: 'package' }] })).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    await expect(publish({ services: [{ id: LASER, name: 'Laser', durationMinutes: 60, package: { serviceId: SERVICE.glowFacial, sessions: 4, intervalWeeks: 2 } }] })).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
  });

  it('options do not count as services: 60 services with options each still publish', async () => {
    const sixty = Array.from({ length: 60 }, (_, index) => ({
      id: `0d000000-0000-4000-8000-${String(index).padStart(12, '0')}`, name: `Service ${index}`, durationMinutes: 30,
      options: Array.from({ length: 5 }, (__, option) => ({ id: `0e${String(index).padStart(6, '0')}-0000-4000-8000-${String(option).padStart(12, '0')}`, name: `Option ${option}`, minutes: 10 }))
    }));
    await expect(publish({ services: sixty })).resolves.toBeUndefined();
  });
});

describe('booking a service with options', () => {
  it('books the chosen options: the composed name, their length and the published prices, never the client\'s', async () => {
    const booked = asBooked(await book(env, pro, { serviceId: LASER, optionIds: [OPTION.upperLip, OPTION.underarm] }));
    expect(booked.serviceName).toBe('Laser hair removal: Underarm + Upper lip');
    expect(Date.parse(booked.endsAt) - Date.parse(booked.startsAt)).toBe(25 * 60_000);
    const stored = await bookingDoc(env, booked.bookingId);
    expect(stored.durationMinutes).toBe(25);
    expect(stored.serviceOptions).toEqual([
      { id: OPTION.underarm, name: 'Underarm', minutes: 10, price: 40 },
      { id: OPTION.upperLip, name: 'Upper lip', minutes: 15, price: 60 }
    ]);
    const manage = (await env.call(getBooking, { token: booked.manageToken })) as Record<string, unknown>;
    expect(manage).toMatchObject({ service: { id: LASER, name: 'Laser hair removal: Underarm + Upper lip' }, durationMinutes: 25 });
    expect(manage.serviceOptions).toEqual([{ id: OPTION.underarm, name: 'Underarm', minutes: 10 }, { id: OPTION.upperLip, name: 'Upper lip', minutes: 15 }]);
  });

  it('repeats the options for each guest, and adds the add-ons once', async () => {
    const booked = asBooked(await book(env, pro, { serviceId: MASSAGE, optionIds: [OPTION.ninety], guests: 1, addOnIds: ['aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'], startsAt: '2026-10-02T17:00:00.000Z' }));
    expect((await bookingDoc(env, booked.bookingId)).durationMinutes).toBe(90 * 2 + 15);
  });

  it('refuses an unknown option, two options of a "one" service, none when there are options, and options on a plain service', async () => {
    const refused = { code: 'INVALID_ARGUMENT', details: { fields: ['optionIds'] } };
    await expect(book(env, pro, { serviceId: LASER, optionIds: ['0f000000-0000-4000-8000-000000000009'] })).rejects.toMatchObject(refused);
    await expect(book(env, pro, { serviceId: MASSAGE, optionIds: [OPTION.sixty, OPTION.ninety] })).rejects.toMatchObject(refused);
    await expect(book(env, pro, { serviceId: MASSAGE })).rejects.toMatchObject(refused);
    await expect(book(env, pro, { serviceId: SERVICE.glowFacial, optionIds: [OPTION.sixty] })).rejects.toMatchObject(refused);
    await expect(env.call(getSlots, { slug: pro.slug, serviceId: MASSAGE, from: '2026-10-02', to: '2026-10-02' })).rejects.toMatchObject(refused);
  });

  it('an old client (no optionIds, a service without options) books exactly as before', async () => {
    const booked = asBooked(await book(env, pro));
    expect(booked.serviceName).toBe('Glow Facial');
    const stored = await bookingDoc(env, booked.bookingId);
    expect(stored.durationMinutes).toBe(60);
    expect(stored).not.toHaveProperty('serviceOptions');
    expect(stored).not.toHaveProperty('package');
  });

  it('offers times for the length of the chosen options, and holds them with their ids', async () => {
    const slots = (await env.call(getSlots, { slug: pro.slug, serviceId: MASSAGE, optionIds: [OPTION.ninety], from: '2026-10-02', to: '2026-10-02' })) as { durationMinutes: number };
    expect(slots.durationMinutes).toBe(90);
    const holdKey = 'hold-key-for-options-0123456789';
    const held = (await env.call(holdSlot, { slug: pro.slug, serviceId: LASER, optionIds: [OPTION.legs], startsAt: FRIDAY_10, holdKey })) as { status: string; holdId: string };
    expect(held.status).toBe('held');
    const hold = (await refs(env.deps.db).hold(held.holdId).get()).data() as HoldDoc;
    expect(hold.optionIds).toEqual([OPTION.legs]);
    expect(hold.endsAt.toMillis() - hold.startsAt.toMillis()).toBe(40 * 60_000);
    expect(await env.call(getHold, { slug: pro.slug, holdKey })).toMatchObject({ serviceId: LASER, optionIds: [OPTION.legs] });
  });

  it('a package books its first session, and the booking carries its terms', async () => {
    const booked = asBooked(await book(env, pro, { serviceId: PACKAGE }));
    expect(booked.serviceName).toBe('10 drainages');
    expect((await bookingDoc(env, booked.bookingId)).package).toEqual({ serviceId: SERVICE.glowFacial, sessions: 10, intervalWeeks: 1 });
    expect(await env.call(getBooking, { token: booked.manageToken })).toMatchObject({ package: { sessions: 10, intervalWeeks: 1 } });
  });

  it('Book again repeats the same options, and another service starts with none', async () => {
    const first = asBooked(await book(env, pro, { serviceId: MASSAGE, optionIds: [OPTION.ninety] }));
    const again = asBooked(await env.call(rebook, { token: first.manageToken, startsAt: '2026-10-03T13:00:00.000Z', idempotencyKey: '7a000000-0000-4000-8000-000000000001' }) as never);
    expect(again.serviceName).toBe('Massage: 90 min');
    await expect(env.call(rebook, { token: first.manageToken, serviceId: LASER, startsAt: '2026-10-06T13:00:00.000Z', idempotencyKey: '7a000000-0000-4000-8000-000000000002' }))
      .rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
  });
});

describe('her own calls carry the options', () => {
  it('registers and updates a hand-added visit with its options, and refuses options that do not add up', async () => {
    const appointmentId = 'c1d2e3f4-a5b6-4c7d-8e9f-0a1b2c3d4e5f';
    const base = {
      appointmentId, serviceId: LASER, serviceName: 'Laser hair removal: Underarm + Upper lip', serviceMinutes: 25,
      startsAt: FRIDAY_10, endsAt: '2026-10-02T13:25:00.000Z', timeZoneID: 'America/Sao_Paulo', client: { name: BIA.name, phone: BIA.phone }
    };
    const options = [{ id: OPTION.underarm, name: 'Underarm', minutes: 10, price: 40 }, { id: OPTION.upperLip, name: 'Upper lip', minutes: 15, price: 60 }];
    await expect(env.call(registerManualBooking, { ...base, serviceOptions: [options[0]] }, owner())).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    await env.call(registerManualBooking, { ...base, serviceOptions: options }, owner());
    expect((await bookingDoc(env, appointmentId)).serviceOptions).toEqual(options);

    await env.call(updateBookingByOwner, {
      bookingId: appointmentId, serviceId: MASSAGE, serviceName: 'Massage: 60 min', serviceMinutes: 60,
      serviceOptions: [{ id: OPTION.sixty, name: '60 min', minutes: 60, price: 150 }], endsAt: '2026-10-02T14:00:00.000Z'
    }, owner());
    expect((await bookingDoc(env, appointmentId)).serviceOptions).toEqual([{ id: OPTION.sixty, name: '60 min', minutes: 60, price: 150 }]);

    await env.call(updateBookingByOwner, {
      bookingId: appointmentId, serviceId: SERVICE.glowFacial, serviceName: 'Glow Facial', serviceMinutes: 60, endsAt: '2026-10-02T14:00:00.000Z'
    }, owner());
    expect(await bookingDoc(env, appointmentId)).not.toHaveProperty('serviceOptions');
  });

  it('offers a waitlist time with the options she picks, and a suggested time keeps the request\'s options', async () => {
    await env.call(joinWaitlist, { slug: pro.slug, serviceId: MASSAGE, name: ANA.name, phone: ANA.phone, locale: 'pt-BR', dayFrom: '2026-10-02', dayTo: '2026-10-09' });
    const waitlistId = (await refs(env.deps.db).waitlist().get()).docs[0]?.id ?? '';
    await expect(env.call(offerWaitlistSlot, { waitlistId, serviceId: MASSAGE, startsAt: FRIDAY_10 }, owner())).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    const offer = (await env.call(offerWaitlistSlot, { waitlistId, serviceId: MASSAGE, optionIds: [OPTION.ninety], startsAt: FRIDAY_10 }, owner())) as { holdKey: string };
    expect(await env.call(getHold, { slug: pro.slug, holdKey: offer.holdKey })).toMatchObject({ optionIds: [OPTION.ninety], endsAt: '2026-10-02T14:30:00.000Z' });

    await publish({ booking: { acceptingBookings: true, requiresApproval: true, maxGuests: 2, maxDaysAhead: 60 } });
    const request = asBooked(await book(env, pro, { client: BIA, serviceId: LASER, optionIds: [OPTION.legs], startsAt: '2026-10-03T13:00:00.000Z' }));
    expect(request.status).toBe('pendingApproval');
    const suggested = (await env.call(suggestBookingTime, { bookingId: request.bookingId, startsAt: '2026-10-03T17:00:00.000Z' }, owner())) as { holdKey: string };
    expect(await env.call(getHold, { slug: pro.slug, holdKey: suggested.holdKey })).toMatchObject({ serviceId: LASER, optionIds: [OPTION.legs], endsAt: '2026-10-03T17:40:00.000Z' });
  });
});
