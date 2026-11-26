import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import { refs } from '../../src/lib/store.js';
import { cancelBookingByOwner } from '../../src/owner/cancelBookingByOwner.js';
import { closeBookingByOwner } from '../../src/owner/closeBookingByOwner.js';
import { getFormContext } from '../../src/public/getFormContext.js';
import { getBooking } from '../../src/token/getBooking.js';
import { ANA, asBooked, BIA, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { captureWorld, ownerContext, publishProfileWithIntake, restoreWorld, seedProfessional } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// JOURNEY-04 (SV-01): her close of a link visit reaches the server, so the client's page says what she decided.
const env = createTestEnv();
let pro: Professional;
let other: Professional;
let world: World;
const MINUTE = 60_000;
const DAY = 86_400_000;
const START = '2026-10-03T13:00:00.000Z';

beforeAll(async () => {
  await resetEmulators(env);
  pro = await seedProfessional(env);
  other = await seedProfessional(env, { uid: 'pro-other', slug: 'other-pro' });
  world = await captureWorld(env, pro);
});

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  env.mail.sent.length = 0;
  await restoreWorld(env, world);
  other = await seedProfessional(env, { uid: 'pro-other', slug: 'other-pro' });
});

const owner = () => ownerContext(pro.uid);
const close = (bookingId: string, outcome: 'completed' | 'noShow' | 'reopened') =>
  env.call(closeBookingByOwner, { bookingId, outcome }, owner());

describe('closeBookingByOwner (JOURNEY-04)', () => {
  it('records a completed visit, and only then does the client page say Completed', async () => {
    const booked = asBooked(await book(env, pro, { startsAt: START, client: { ...ANA, email: 'ana@example.com' } }));
    env.clock.set(Date.parse(booked.endsAt) + 30 * MINUTE);
    env.mail.sent.length = 0;
    // Past and not closed: still confirmed, so the page cannot read "Completed" from the clock.
    expect(await env.call(getBooking, { token: booked.manageToken })).toMatchObject({ status: 'confirmed', phase: 'past' });

    expect(await close(booked.bookingId, 'completed')).toEqual({ status: 'completed' });

    const stored = await bookingDoc(env, booked.bookingId);
    expect(stored.status).toBe('completed');
    expect(stored.lastClientAction).toBeUndefined();
    expect(await env.call(getBooking, { token: booked.manageToken })).toMatchObject({ status: 'completed', phase: 'past' });
    // A replay from the queue is the same answer; nothing is e-mailed.
    expect(await close(booked.bookingId, 'completed')).toEqual({ status: 'completed' });
    expect(env.mail.sent).toHaveLength(0);
  });

  it('writes only the status and updatedAt', async () => {
    const booked = asBooked(await book(env, pro, { startsAt: START }));
    const before = await bookingDoc(env, booked.bookingId);
    env.clock.set(Date.parse(booked.endsAt) + MINUTE);

    await close(booked.bookingId, 'completed');

    const after = await bookingDoc(env, booked.bookingId);
    const { status: _s, updatedAt: _u, ...rest } = after;
    const { status: _bs, updatedAt: _bu, ...restBefore } = before;
    expect(rest).toEqual(restBefore);
  });

  it('lets her correct a completed visit into a no-show and back, and reopen it', async () => {
    const booked = asBooked(await book(env, pro, { startsAt: START }));
    env.clock.set(Date.parse(booked.endsAt) + MINUTE);

    expect(await close(booked.bookingId, 'completed')).toEqual({ status: 'completed' });
    expect(await close(booked.bookingId, 'noShow')).toEqual({ status: 'noShow' });
    expect(await env.call(getBooking, { token: booked.manageToken })).toMatchObject({ status: 'noShow' });
    expect(await close(booked.bookingId, 'completed')).toEqual({ status: 'completed' });
    expect(await close(booked.bookingId, 'reopened')).toEqual({ status: 'confirmed' });
    expect((await bookingDoc(env, booked.bookingId)).status).toBe('confirmed');
    // Reopening a visit that is on already is a replay.
    expect(await close(booked.bookingId, 'reopened')).toEqual({ status: 'confirmed' });
  });

  it('keeps the check-in closed after a no-show and open after a completed visit', async () => {
    await publishProfileWithIntake(env, pro);
    const booked = asBooked(await book(env, pro, { startsAt: START }));
    env.clock.set(Date.parse(booked.endsAt) + MINUTE);

    await close(booked.bookingId, 'noShow');
    expect(await env.call(getFormContext, { token: booked.manageToken })).toMatchObject({ checkIn: { available: false } });
    await close(booked.bookingId, 'completed');
    expect(await env.call(getFormContext, { token: booked.manageToken })).toMatchObject({ checkIn: { available: true } });
  });

  it('refuses to reopen a visit whose time was booked by someone else after her close', async () => {
    const booked = asBooked(await book(env, pro, { startsAt: START }));
    // She may close at any time: a no-show recorded before the start frees the time on her page.
    expect(await close(booked.bookingId, 'noShow')).toEqual({ status: 'noShow' });
    asBooked(await book(env, pro, { startsAt: START, client: BIA }));

    await expect(close(booked.bookingId, 'reopened')).rejects.toMatchObject({ code: 'CONFLICT' });
    expect((await bookingDoc(env, booked.bookingId)).status).toBe('noShow');
  });

  it('reopens a visit that has ended without looking at the calendar', async () => {
    const booked = asBooked(await book(env, pro, { startsAt: START }));
    env.clock.set(Date.parse(booked.endsAt) + MINUTE);
    await close(booked.bookingId, 'noShow');

    expect(await close(booked.bookingId, 'reopened')).toEqual({ status: 'confirmed' });
  });

  it('answers BOOKING_NOT_ACTIVE for a request and for a cancelled visit', async () => {
    await refs(env.deps.db).profile(pro.slug).update({ 'booking.requiresApproval': true });
    const request = asBooked(await book(env, pro, { startsAt: START }));
    expect(request.status).toBe('pendingApproval');
    await expect(close(request.bookingId, 'completed')).rejects.toMatchObject({ code: 'BOOKING_NOT_ACTIVE' });

    await refs(env.deps.db).profile(pro.slug).update({ 'booking.requiresApproval': false });
    const booked = asBooked(await book(env, pro, { startsAt: '2026-10-02T13:00:00.000Z', client: BIA }));
    await env.call(cancelBookingByOwner, { bookingId: booked.bookingId }, owner());
    await expect(close(booked.bookingId, 'completed')).rejects.toMatchObject({ code: 'BOOKING_NOT_ACTIVE' });
    await expect(close(booked.bookingId, 'reopened')).rejects.toMatchObject({ code: 'BOOKING_NOT_ACTIVE' });
  });

  it('answers NOT_FOUND for another professional\'s booking and after the links lapsed', async () => {
    const booked = asBooked(await book(env, pro, { startsAt: START }));
    await expect(env.call(closeBookingByOwner, { bookingId: booked.bookingId, outcome: 'completed' }, ownerContext(other.uid)))
      .rejects.toMatchObject({ code: 'NOT_FOUND' });
    await expect(close('no-such-booking', 'completed')).rejects.toMatchObject({ code: 'NOT_FOUND' });

    env.clock.set(Date.parse(booked.endsAt) + 8 * DAY);
    await expect(close(booked.bookingId, 'completed')).rejects.toMatchObject({ code: 'NOT_FOUND' });
  });
});
