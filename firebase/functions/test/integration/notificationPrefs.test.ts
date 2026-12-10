import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import type { AccountDoc, BookingDoc } from '../../src/lib/docs.js';
import { refs, ts } from '../../src/lib/store.js';
import { registerManualBooking } from '../../src/owner/registerManualBooking.js';
import { setNotificationPrefs } from '../../src/owner/setNotificationPrefs.js';
import { cancelBooking } from '../../src/token/cancelBooking.js';
import { handleBookingWritten } from '../../src/triggers/handleBookingWritten.js';
import { handleInboxItemCreated } from '../../src/triggers/handleInboxItemCreated.js';
import { asBooked, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { captureWorld, ownerContext, restoreWorld, seedProfessional } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// SET-02: her "New bookings" / "Cancellations" switches and quiet hours decide the pushes the server sends.
const env = createTestEnv();
let pro: Professional;
let world: World;
const START = '2026-10-03T13:00:00.000Z';

beforeAll(async () => {
  await resetEmulators(env);
  pro = await seedProfessional(env);
  world = await captureWorld(env, pro);
});

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  env.push.calls.length = 0;
  await restoreWorld(env, world);
  await refs(env.deps.db).devices(pro.uid).doc('phone-1').set({ fcmToken: 'f'.repeat(40), platform: 'ios', lastSeenAt: ts(0) });
});

const owner = () => ownerContext(pro.uid);

async function trigger(bookingId: string, before: BookingDoc | undefined) {
  await handleBookingWritten(env.deps, bookingId, before, await bookingDoc(env, bookingId));
}

describe('setNotificationPrefs (SET-02)', () => {
  it('stores her choices on the account, replacing the last ones', async () => {
    await env.call(setNotificationPrefs, {
      newBookings: false, cancellations: true, quietHours: { fromMinutes: 1320, untilMinutes: 420 }, timeZoneID: 'America/Sao_Paulo'
    }, owner());
    await env.call(setNotificationPrefs, { newBookings: true, cancellations: false, timeZoneID: 'Europe/Lisbon' }, owner());

    const account = (await refs(env.deps.db).account(pro.uid).get()).data() as AccountDoc;
    expect(account.notificationPrefs).toMatchObject({ newBookings: true, cancellations: false, timeZoneID: 'Europe/Lisbon' });
    expect(account.notificationPrefs?.quietHours).toBeUndefined();
  });

  it('refuses a minute outside the day and an unknown time zone', async () => {
    await expect(env.call(setNotificationPrefs, {
      newBookings: true, cancellations: true, quietHours: { fromMinutes: 1440, untilMinutes: 0 }, timeZoneID: 'America/Sao_Paulo'
    }, owner())).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    await expect(env.call(setNotificationPrefs, { newBookings: true, cancellations: true, timeZoneID: 'Mars/Base' }, owner()))
      .rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
  });

  it('skips the new booking and the cancellation she switched off, but rings for one today', async () => {
    await env.call(setNotificationPrefs, { newBookings: false, cancellations: false, timeZoneID: 'America/Sao_Paulo' }, owner());
    const later = asBooked(await book(env, pro, { startsAt: START }));
    await trigger(later.bookingId, undefined);
    const before = await bookingDoc(env, later.bookingId);
    await env.call(cancelBooking, { token: later.manageToken });
    await trigger(later.bookingId, before);
    expect(env.push.calls).toHaveLength(0);

    env.clock.set(Date.parse(START) - 3 * 3_600_000);
    const today = asBooked(await book(env, pro, { startsAt: '2026-10-03T17:00:00.000Z', client: { name: 'Bia Lima', phone: '+5511976543210' } }));
    await trigger(today.bookingId, undefined);
    expect(env.push.messages()).toEqual([{ kind: 'booking', id: today.bookingId, event: 'new' }]);
  });

  it('sends a passive alert inside her quiet hours', async () => {
    // 15:00 UTC is 12:00 in Sao Paulo.
    await env.call(setNotificationPrefs, {
      newBookings: true, cancellations: true, quietHours: { fromMinutes: 11 * 60, untilMinutes: 13 * 60 }, timeZoneID: 'America/Sao_Paulo'
    }, owner());
    const booked = asBooked(await book(env, pro, { startsAt: START }));

    await trigger(booked.bookingId, undefined);

    expect(env.push.messages()).toEqual([{ kind: 'booking', id: booked.bookingId, event: 'new', passive: true }]);
  });

  it('rings a new mailbox item with the generic alert, and only wakes the app for a check-in she switched off (D67)', async () => {
    await handleInboxItemCreated(env.deps, pro.uid, 'item-1', 'checkin');
    await env.call(setNotificationPrefs, { newBookings: true, cancellations: true, clientCheckIns: false, timeZoneID: 'America/Sao_Paulo' }, owner());
    await handleInboxItemCreated(env.deps, pro.uid, 'item-2', 'checkin');
    // SEC-09: past the one-ring window of item-1.
    env.clock.advance(11 * 60_000);
    await handleInboxItemCreated(env.deps, pro.uid, 'item-3', 'intake');
    // D71: a data request starts a legal deadline, so it rings with the check-ins switch off.
    await handleInboxItemCreated(env.deps, pro.uid, 'item-4', 'datarequest');

    expect(env.push.messages()).toEqual([
      { kind: 'mailbox', id: 'item-1' },
      { kind: 'mailbox', id: 'item-2', silent: true },
      { kind: 'mailbox', id: 'item-3' },
      { kind: 'mailbox', id: 'item-4' }
    ]);
  });

  it('never echoes a visit she added by hand', async () => {
    const appointmentId = 'b6c1d2e3-f405-4a6b-8c7d-9e0f1a2b3c4d';
    await env.call(registerManualBooking, {
      appointmentId, serviceName: 'Glow Facial', startsAt: START, endsAt: '2026-10-03T14:00:00.000Z', timeZoneID: 'America/Sao_Paulo',
      client: { name: 'Ana Costa', phone: '+5511987654321' }
    }, owner());

    await trigger(appointmentId, undefined);

    expect(env.push.calls).toHaveLength(0);
  });
});
