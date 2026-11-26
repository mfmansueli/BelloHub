import { beforeEach, describe, expect, it } from 'vitest';

import { runCleanup } from '../../src/jobs/cleanup.js';
import { refs } from '../../src/lib/store.js';
import { claimSlug } from '../../src/owner/claimSlug.js';
import { publishProfile } from '../../src/owner/publishProfile.js';
import { registerDevice } from '../../src/owner/registerDevice.js';
import { getPublicPage } from '../../src/public/getPublicPage.js';
import { getSlots } from '../../src/public/getSlots.js';
import { holdSlot } from '../../src/public/holdSlot.js';
import { getBooking } from '../../src/token/getBooking.js';
import { rescheduleBooking } from '../../src/token/rescheduleBooking.js';
import { asBooked, BIA, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { mariaProfile, ownerContext, SERVICE, seedProfessional } from '../support/seed.js';
import type { Professional } from '../support/seed.js';

// SV-04: the older server fixes the wave-5 sweep listed.
const env = createTestEnv();
let pro: Professional;
const who = () => ownerContext(pro.uid);
const START = '2026-10-03T13:00:00.000Z';

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  pro = await seedProfessional(env);
});

describe('a push token follows the account that registered it last (ENTRY-ACCOUNT-07)', () => {
  it('leaves the previous account when the same iPhone signs in to another one', async () => {
    const other = await seedProfessional(env, { uid: 'pro-other', slug: 'other-pro' });
    const token = `fcm-${'a'.repeat(60)}`;
    await env.call(registerDevice, { fcmToken: token, platform: 'ios' }, who());
    await env.call(registerDevice, { fcmToken: `fcm-${'b'.repeat(60)}`, platform: 'ios' }, who());

    await env.call(registerDevice, { fcmToken: token, platform: 'ios' }, ownerContext(other.uid));

    const mine = (await refs(env.deps.db).devices(pro.uid).get()).docs.map((doc) => (doc.data() as { fcmToken: string }).fcmToken);
    expect(mine).toEqual([`fcm-${'b'.repeat(60)}`]);
    expect((await refs(env.deps.db).devices(other.uid).get()).docs.map((doc) => (doc.data() as { fcmToken: string }).fcmToken)).toEqual([token]);
    // Registering it again on the same account keeps it there.
    await env.call(registerDevice, { fcmToken: token, platform: 'ios' }, ownerContext(other.uid));
    expect((await refs(env.deps.db).devices(other.uid).get()).size).toBe(1);
  });
});

describe('"Take page offline" with no service left (flow-booking item 1)', () => {
  it('publishes an offline page with no services, and still refuses a live page with none', async () => {
    const offline = mariaProfile(pro.inboxKey, { services: [], addOns: [] });
    offline.booking = { ...offline.booking, acceptingBookings: false };
    expect(await env.call(publishProfile, { profile: offline }, who())).toMatchObject({ slug: pro.slug });
    expect(await env.call(getPublicPage, { slug: pro.slug })).toMatchObject({ profile: { services: [], booking: { acceptingBookings: false } } });

    const live = mariaProfile(pro.inboxKey, { services: [], addOns: [] });
    await expect(env.call(publishProfile, { profile: live }, who())).rejects.toMatchObject({ code: 'INVALID_ARGUMENT', details: { fields: ['profile.services'] } });
  });
});

describe('the address she left keeps working for every public call (D62-10, flow-web section 8)', () => {
  async function moveTo(slug: string): Promise<void> {
    await env.call(claimSlug, { slug }, who());
    await env.call(publishProfile, { profile: mariaProfile(pro.inboxKey) }, who());
  }

  it('answers slots, holds and bookings on the old address for the new page', async () => {
    await moveTo('maria-new');

    const slots = (await env.call(getSlots, { slug: 'maria', serviceId: SERVICE.glowFacial, from: '2026-10-02', to: '2026-10-02' })) as { days: unknown[] };
    expect(slots.days.length).toBeGreaterThan(0);
    expect(await env.call(holdSlot, { slug: 'maria', serviceId: SERVICE.glowFacial, startsAt: START, holdKey: 'hold-key-0123456789abcdef' }))
      .toMatchObject({ status: 'held' });
    const booked = asBooked(await book(env, pro, { slug: 'maria', startsAt: '2026-10-03T17:00:00.000Z', client: BIA }));
    expect((await bookingDoc(env, booked.bookingId)).slug).toBe('maria-new');
  });

  it('lets a booking made before the move be moved from its link', async () => {
    const booked = asBooked(await book(env, pro, { startsAt: START }));
    await moveTo('maria-new');

    // The client's page and her calendar file still open (they read the page the old address leads to).
    expect(await env.call(getBooking, { token: booked.manageToken })).toMatchObject({ slug: 'maria', professional: { displayName: 'Maria Souza' } });
    expect(await env.call(rescheduleBooking, { token: booked.manageToken, startsAt: '2026-10-03T17:00:00.000Z' })).toMatchObject({ status: 'moved' });
  });

  it('stops following the old address once the cleanup releases it after its year', async () => {
    await moveTo('maria-new');
    env.clock.advance(366 * 86_400_000);
    await runCleanup(env.deps, env.clock.now());
    await expect(env.call(getSlots, { slug: 'maria', serviceId: SERVICE.glowFacial, from: '2027-10-02', to: '2027-10-02' })).rejects.toMatchObject({ code: 'NOT_FOUND' });
  });
});
