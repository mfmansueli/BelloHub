import { randomUUID } from 'node:crypto';

import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import type { ContactDoc } from '../../src/lib/docs.js';
import { refs } from '../../src/lib/store.js';
import { cancelBookingByOwner } from '../../src/owner/cancelBookingByOwner.js';
import { markNoShow } from '../../src/owner/markNoShow.js';
import { restoreBookingByOwner } from '../../src/owner/restoreBookingByOwner.js';
import { updateBookingByOwner } from '../../src/owner/updateBookingByOwner.js';
import { cancelBooking } from '../../src/token/cancelBooking.js';
import { getBooking } from '../../src/token/getBooking.js';
import { ANA, asBooked, BIA, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { captureWorld, ownerContext, restoreWorld, seedProfessional, SERVICE } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// Her undo and edit of visits the server knows (WORK-06, WORK-07): unmark a no-show, restore her own cancellation,
// change the service.
const env = createTestEnv();
let pro: Professional;
let world: World;
const MINUTE = 60_000;
const START = '2026-10-03T13:00:00.000Z';

beforeAll(async () => {
  await resetEmulators(env);
  pro = await seedProfessional(env);
  world = await captureWorld(env, pro);
});

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  env.mail.sent.length = 0;
  await restoreWorld(env, world);
});

const owner = () => ownerContext(pro.uid);
const withEmail = { ...ANA, email: 'ana@example.com' };

describe('markNoShow unmark (WORK-06)', () => {
  it('forgets the mark and puts the booking back to confirmed, so her page no longer says missed', async () => {
    const booked = asBooked(await book(env, pro, { startsAt: START }));
    env.clock.set(Date.parse(booked.startsAt) + 20 * MINUTE);
    const markId = randomUUID();
    await env.call(markNoShow, { phone: ANA.phone, action: 'mark', markId, bookingId: booked.bookingId }, owner());
    expect((await bookingDoc(env, booked.bookingId)).status).toBe('noShow');

    const outcome = (await env.call(markNoShow, { phone: ANA.phone, action: 'unmark', markId, bookingId: booked.bookingId }, owner())) as { counted: number };

    expect(outcome.counted).toBe(0);
    expect((await bookingDoc(env, booked.bookingId)).status).toBe('confirmed');
    expect(await env.call(getBooking, { token: booked.manageToken })).toMatchObject({ status: 'confirmed' });
  });

  it('needs the mark id', async () => {
    await expect(env.call(markNoShow, { phone: ANA.phone, action: 'unmark' }, owner())).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
  });
});

describe('restoreBookingByOwner (WORK-06)', () => {
  it('confirms her cancelled visit again and tells the client it is back on, with a fresh link', async () => {
    const booked = asBooked(await book(env, pro, { startsAt: START, client: withEmail }));
    await env.call(cancelBookingByOwner, { bookingId: booked.bookingId }, owner());
    env.clock.advance(5 * MINUTE);
    env.mail.sent.length = 0;

    expect(await env.call(restoreBookingByOwner, { bookingId: booked.bookingId }, owner())).toEqual({ status: 'confirmed' });

    const stored = await bookingDoc(env, booked.bookingId);
    expect(stored.status).toBe('confirmed');
    expect(stored.cancelledBy).toBeUndefined();
    expect(stored.cancelledAt).toBeUndefined();
    expect(env.mail.sent).toHaveLength(1);
    expect(env.mail.sent[0]?.subject).toContain('de volta');
    expect(env.mail.sent[0]?.text).toMatch(/\/m\/[A-Za-z0-9_-]{22}/);
    // A second undo (a replay from the queue) is the same success, with no second e-mail.
    expect(await env.call(restoreBookingByOwner, { bookingId: booked.bookingId }, owner())).toEqual({ status: 'confirmed' });
    expect(env.mail.sent).toHaveLength(1);
  });

  it('JOURNEY-02: undoes a client cancel she recorded, with no e-mail and without its late mark', async () => {
    await refs(env.deps.db).availability(pro.uid).update({ 'noShow.lateCancelCounts': true });
    const booked = asBooked(await book(env, pro, { startsAt: START, client: withEmail }));
    env.clock.set(Date.parse(START) - 2 * 60 * MINUTE);
    await env.call(cancelBookingByOwner, { bookingId: booked.bookingId, by: 'client' }, owner());
    const cancelled = await bookingDoc(env, booked.bookingId);
    const contactRef = refs(env.deps.db).contact(pro.uid, cancelled.phoneHash);
    expect(((await contactRef.get()).data() as ContactDoc).marks).toHaveLength(1);
    env.clock.advance(5 * MINUTE);
    env.mail.sent.length = 0;

    expect(await env.call(restoreBookingByOwner, { bookingId: booked.bookingId }, owner())).toEqual({ status: 'confirmed' });

    const stored = await bookingDoc(env, booked.bookingId);
    expect(stored.status).toBe('confirmed');
    expect(stored.recordedByOwner).toBeUndefined();
    expect(stored.isLateCancellation).toBeUndefined();
    expect(((await contactRef.get()).data() as ContactDoc).marks).toEqual([]);
    expect(env.mail.sent).toHaveLength(0);
  });

  it("refuses the client's own cancellation, an undo too late, and a time somebody took meanwhile", async () => {
    const theirs = asBooked(await book(env, pro, { startsAt: START }));
    await env.call(cancelBooking, { token: theirs.manageToken });
    await expect(env.call(restoreBookingByOwner, { bookingId: theirs.bookingId }, owner())).rejects.toMatchObject({ code: 'BOOKING_NOT_ACTIVE' });

    const late = asBooked(await book(env, pro, { startsAt: '2026-10-03T17:00:00.000Z', client: BIA }));
    await env.call(cancelBookingByOwner, { bookingId: late.bookingId }, owner());
    env.clock.advance(61 * MINUTE);
    await expect(env.call(restoreBookingByOwner, { bookingId: late.bookingId }, owner())).rejects.toMatchObject({ code: 'BOOKING_NOT_ACTIVE' });

    const taken = asBooked(await book(env, pro, { startsAt: '2026-10-03T19:00:00.000Z', client: { ...BIA, phone: '+5511933330000' } }));
    await env.call(cancelBookingByOwner, { bookingId: taken.bookingId }, owner());
    asBooked(await book(env, pro, { startsAt: '2026-10-03T19:00:00.000Z', client: { ...ANA, phone: '+5511944440000' } }));
    await expect(env.call(restoreBookingByOwner, { bookingId: taken.bookingId }, owner())).rejects.toMatchObject({ code: 'CONFLICT' });
  });
});

describe('updateBookingByOwner (WORK-07)', () => {
  it('changes the service and the end, keeps the start, and e-mails the client', async () => {
    const booked = asBooked(await book(env, pro, { startsAt: START, client: withEmail }));
    env.mail.sent.length = 0;

    const outcome = (await env.call(updateBookingByOwner, {
      bookingId: booked.bookingId, serviceId: SERVICE.brazilianGlow, serviceName: 'Brazilian Glow', serviceMinutes: 90,
      endsAt: '2026-10-03T14:30:00.000Z'
    }, owner())) as { endsAt: string };

    expect(outcome.endsAt).toBe('2026-10-03T14:30:00.000Z');
    const stored = await bookingDoc(env, booked.bookingId);
    expect(stored).toMatchObject({ serviceId: SERVICE.brazilianGlow, serviceName: 'Brazilian Glow', durationMinutes: 90 });
    expect(stored.startsAt.toMillis()).toBe(Date.parse(START));
    expect(stored.purgeAt.toMillis()).toBe(Date.parse('2026-10-03T14:30:00.000Z') + 7 * 24 * 60 * MINUTE);
    expect(env.mail.sent[0]?.text).toContain('Brazilian Glow');
    expect(await env.call(getBooking, { token: booked.manageToken })).toMatchObject({ service: { name: 'Brazilian Glow' } });
  });

  it('refuses a length that does not add up, an overlap and a visit that ended', async () => {
    const booked = asBooked(await book(env, pro, { startsAt: START }));
    await expect(env.call(updateBookingByOwner, {
      bookingId: booked.bookingId, serviceName: 'Brazilian Glow', serviceMinutes: 90, endsAt: '2026-10-03T14:00:00.000Z'
    }, owner())).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });

    asBooked(await book(env, pro, { startsAt: '2026-10-03T14:15:00.000Z', client: BIA }));
    await expect(env.call(updateBookingByOwner, {
      bookingId: booked.bookingId, serviceName: 'Brazilian Glow', serviceMinutes: 90, endsAt: '2026-10-03T14:30:00.000Z'
    }, owner())).rejects.toMatchObject({ code: 'CONFLICT' });

    env.clock.set(Date.parse(booked.endsAt));
    await expect(env.call(updateBookingByOwner, {
      bookingId: booked.bookingId, serviceName: 'Glow Facial', serviceMinutes: 60, endsAt: booked.endsAt
    }, owner())).rejects.toMatchObject({ code: 'BOOKING_NOT_ACTIVE' });
    await expect(env.call(updateBookingByOwner, {
      bookingId: booked.bookingId, serviceName: 'Glow Facial', serviceMinutes: 60, endsAt: booked.endsAt
    }, ownerContext('someone-else'))).rejects.toMatchObject({ code: 'NOT_FOUND' });
  });
});
