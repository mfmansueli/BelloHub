import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import { cancelBookingByOwner } from '../../src/owner/cancelBookingByOwner.js';
import { markClientConfirmed } from '../../src/owner/markClientConfirmed.js';
import { getBooking } from '../../src/token/getBooking.js';
import { asBooked, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { captureWorld, ownerContext, restoreWorld, seedProfessional } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// D62-8 "She confirmed": her mark reaches the server, so the client's page shows the visit as confirmed.
const env = createTestEnv();
let pro: Professional;
let world: World;

beforeAll(async () => {
  await resetEmulators(env);
  pro = await seedProfessional(env);
  world = await captureWorld(env, pro);
});

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  await restoreWorld(env, world);
});

const owner = () => ownerContext(pro.uid);

describe('markClientConfirmed (D62-8)', () => {
  it('confirms the visit on the client page, once, without telling her own phone', async () => {
    const booked = asBooked(await book(env, pro));

    const first = (await env.call(markClientConfirmed, { bookingId: booked.bookingId }, owner())) as { clientConfirmedAt: string };
    env.clock.advance(60_000);
    const again = (await env.call(markClientConfirmed, { bookingId: booked.bookingId }, owner())) as { clientConfirmedAt: string };

    expect(again.clientConfirmedAt).toBe(first.clientConfirmedAt);
    const stored = await bookingDoc(env, booked.bookingId);
    expect(stored.confirmedBy).toBe('professional');
    expect(stored.lastClientAction).toBeUndefined();
    const page = (await env.call(getBooking, { token: booked.manageToken })) as { clientConfirmedAt?: string; actions: { canConfirmPresence: boolean } };
    expect(page.clientConfirmedAt).toBe(first.clientConfirmedAt);
  });

  it("refuses someone else's booking, a cancelled one and one that has ended", async () => {
    const booked = asBooked(await book(env, pro));
    await expect(env.call(markClientConfirmed, { bookingId: booked.bookingId }, ownerContext('someone-else'))).rejects.toMatchObject({ code: 'NOT_FOUND' });

    env.clock.set(Date.parse(booked.endsAt));
    await expect(env.call(markClientConfirmed, { bookingId: booked.bookingId }, owner())).rejects.toMatchObject({ code: 'BOOKING_NOT_ACTIVE' });

    env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
    await env.call(cancelBookingByOwner, { bookingId: booked.bookingId }, owner());
    await expect(env.call(markClientConfirmed, { bookingId: booked.bookingId }, owner())).rejects.toMatchObject({ code: 'BOOKING_NOT_ACTIVE' });
  });
});
