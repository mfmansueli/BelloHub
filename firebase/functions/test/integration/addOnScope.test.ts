import { beforeEach, describe, expect, it } from 'vitest';

import type { PublicProfileInput } from '../../src/contracts/profile.js';
import type { PublicProfileDoc } from '../../src/lib/docs.js';
import { publishProfile } from '../../src/owner/publishProfile.js';
import { getPublicPage } from '../../src/public/getPublicPage.js';
import { getSlots } from '../../src/public/getSlots.js';
import { holdSlot } from '../../src/public/holdSlot.js';
import { asBooked, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { ADDON, FRIDAY_10, SERVICE, mariaProfile, ownerContext, seedProfessional } from '../support/seed.js';
import type { Professional } from '../support/seed.js';

// D190 "Shows with": an add-on can be limited to some services or categories. The page offers it only there, and the
// server refuses a booking (and slots and holds) that pairs it with any other service.
const env = createTestEnv();
let pro: Professional;
const owner = () => ownerContext(pro.uid);

const LASER = '44444444-4444-4444-8444-444444444444';
const SCRUB = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb';
const SOOTHE = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc';
const refused = { code: 'INVALID_ARGUMENT', details: { fields: ['addOnIds'] } };

function profile(overrides: Partial<PublicProfileInput> = {}): PublicProfileInput {
  const base = mariaProfile(pro.inboxKey);
  return mariaProfile(pro.inboxKey, {
    services: [
      { ...base.services[0]!, category: 'Face' },
      ...base.services.slice(1),
      { id: LASER, name: 'Laser hair removal', category: 'Hair removal', durationMinutes: 30 }
    ],
    addOns: [
      { id: ADDON.mask, name: 'Hydration mask', minutes: 15, showsWithServiceIDs: [], showsWithCategories: [] },
      { id: SCRUB, name: 'Scrub', minutes: 10, showsWithServiceIDs: [SERVICE.glowFacial] },
      // Her own spelling: case, accents and spaces do not matter, as in the app.
      { id: SOOTHE, name: 'Soothing gel', minutes: 5, showsWithCategories: ['  HAIR   removál '] }
    ],
    ...overrides
  });
}

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  pro = await seedProfessional(env);
  await env.call(publishProfile, { profile: profile() }, owner());
});

describe('add-ons that show only with some services (D190)', () => {
  it('stores both lists on the page and serves them as published', async () => {
    const page = ((await env.call(getPublicPage, { slug: pro.slug })) as { profile: PublicProfileDoc }).profile;
    expect(page.addOns.find((addOn) => addOn.id === SCRUB)?.showsWithServiceIDs).toEqual([SERVICE.glowFacial]);
    expect(page.addOns.find((addOn) => addOn.id === SOOTHE)?.showsWithCategories).toEqual(['  HAIR   removál '.trim()]);
  });

  it('refuses lists longer than 60 and service ids that are not ids', async () => {
    const ids = Array.from({ length: 61 }, (_, index) => `0d000000-0000-4000-8000-${String(index).padStart(12, '0')}`);
    const withScope = (scope: object) =>
      env.call(publishProfile, { profile: profile({ addOns: [{ id: SCRUB, name: 'Scrub', minutes: 10, ...scope }] }) }, owner());
    await expect(withScope({ showsWithServiceIDs: ids })).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    await expect(withScope({ showsWithCategories: ids.map((_, index) => `C${index}`) })).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    await expect(withScope({ showsWithServiceIDs: ['facial'] })).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
  });

  it('books an add-on with a service it shows with: by id, by category, or with every service', async () => {
    const byId = asBooked(await book(env, pro, { serviceId: SERVICE.glowFacial, addOnIds: [SCRUB, ADDON.mask] }));
    expect((await bookingDoc(env, byId.bookingId)).durationMinutes).toBe(60 + 10 + 15);
    const byCategory = asBooked(await book(env, pro, { serviceId: LASER, addOnIds: [SOOTHE, ADDON.mask], startsAt: '2026-10-02T17:00:00.000Z' }));
    expect((await bookingDoc(env, byCategory.bookingId)).durationMinutes).toBe(30 + 5 + 15);
  });

  it('refuses an add-on with any other service, in bookings, slots and holds', async () => {
    await expect(book(env, pro, { serviceId: LASER, addOnIds: [SCRUB] })).rejects.toMatchObject(refused);
    await expect(book(env, pro, { serviceId: SERVICE.glowFacial, addOnIds: [SOOTHE] })).rejects.toMatchObject(refused);
    await expect(book(env, pro, { serviceId: SERVICE.brazilianGlow, addOnIds: [SOOTHE] })).rejects.toMatchObject(refused);
    await expect(env.call(getSlots, { slug: pro.slug, serviceId: LASER, addOnIds: [SCRUB], from: '2026-10-02', to: '2026-10-02' }))
      .rejects.toMatchObject(refused);
    await expect(env.call(holdSlot, { slug: pro.slug, serviceId: SERVICE.deepCleansing, addOnIds: [SCRUB], startsAt: FRIDAY_10, holdKey: 'k'.repeat(24) }))
      .rejects.toMatchObject(refused);
  });

  it('an add-on with no lists, as older apps publish it, goes with every service', async () => {
    await env.call(publishProfile, { profile: mariaProfile(pro.inboxKey) }, owner());
    asBooked(await book(env, pro, { serviceId: SERVICE.deepCleansing, addOnIds: [ADDON.mask] }));
  });
});
