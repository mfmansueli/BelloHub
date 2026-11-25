import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import { reminderDueAt, runReminders } from '../../src/jobs/sendReminders.js';
import { moveBookingByOwner } from '../../src/owner/moveBookingByOwner.js';
import { cancelBooking } from '../../src/token/cancelBooking.js';
import { getBooking } from '../../src/token/getBooking.js';
import { ANA, asBooked, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { captureWorld, ownerContext, restoreWorld, seedProfessional } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// D62-4: with WhatsApp automation off (v1), the client gets a reminder e-mail the day before, at the professional's
// reminder hour in her time zone, with the personal link. One per visit; a cancellation stops it, a move re-arms it.
const env = createTestEnv();
let pro: Professional;
let world: World;
const START = '2026-10-03T13:00:00.000Z'; // Saturday 10:00 in Sao Paulo
const LATER = '2026-10-03T17:00:00.000Z';
const dueAt = reminderDueAt(Date.parse(START), 'America/Sao_Paulo', 18);
const HELENA = { ...ANA, email: 'helena@example.com' };

beforeAll(async () => {
  await resetEmulators(env);
  pro = await seedProfessional(env);
  world = await captureWorld(env, pro);
});

beforeEach(async () => {
  await resetEmulators(env);
  await restoreWorld(env, world);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  env.mail.sent.length = 0;
});

const reminders = () => env.mail.sent.filter((message) => message.subject.startsWith('Amanhã'));

describe('reminder e-mail (D62-4)', () => {
  it('sends one reminder at 18:00 the day before, in her language, with a link that opens the visit', async () => {
    const booked = asBooked(await book(env, pro, { client: HELENA, startsAt: START }));

    expect(await runReminders(env.deps, dueAt - 1)).toMatchObject({ sent: 0 });
    expect(await runReminders(env.deps, dueAt)).toEqual({ skipped: false, sent: 1, failed: 0 });

    const [message] = reminders();
    expect(reminders()).toHaveLength(1);
    expect(message?.to).toBe('helena@example.com');
    expect(message?.text).toMatch(/sábado/);
    const token = /https:\/\/bellohub\.test\/m\/([A-Za-z0-9_-]{22})/.exec(message?.text ?? '')?.[1];
    expect(token).toBeDefined();
    expect(await env.call(getBooking, { token })).toMatchObject({ bookingId: booked.bookingId });
    expect(env.whatsapp.sent).toHaveLength(0);

    expect(await runReminders(env.deps, dueAt + 5 * 60_000)).toMatchObject({ sent: 0 });
    expect(reminders()).toHaveLength(1);
  });

  // A visit booked after the reminder hour gets none either (its confirmation just went out): unit/reminders.test.ts.
  it('sends nothing for a cancelled visit or a visit without an e-mail', async () => {
    const cancelled = asBooked(await book(env, pro, { client: HELENA, startsAt: START }));
    await env.call(cancelBooking, { token: cancelled.manageToken });
    asBooked(await book(env, pro, { client: { ...ANA, phone: '+5511912345678' }, startsAt: LATER }));

    expect(await runReminders(env.deps, dueAt)).toMatchObject({ sent: 0 });
    expect(reminders()).toHaveLength(0);
  });

  it('reminds a moved visit again, for its new time', async () => {
    const booked = asBooked(await book(env, pro, { client: HELENA, startsAt: START }));
    expect(await runReminders(env.deps, dueAt)).toMatchObject({ sent: 1 });

    env.clock.set(dueAt + 60_000);
    await env.call(moveBookingByOwner, { bookingId: booked.bookingId, startsAt: LATER }, ownerContext(pro.uid));
    expect((await bookingDoc(env, booked.bookingId)).reminderSentAt).toBeUndefined();

    expect(await runReminders(env.deps, dueAt + 5 * 60_000)).toMatchObject({ sent: 1 });
    expect(reminders()).toHaveLength(2);
  });

  it('releases a reminder whose e-mail failed, so a later run sends it once', async () => {
    asBooked(await book(env, pro, { client: HELENA, startsAt: START }));
    env.mail.failNext = true;

    expect(await runReminders(env.deps, dueAt)).toEqual({ skipped: false, sent: 0, failed: 1 });
    expect(await runReminders(env.deps, dueAt + 5 * 60_000)).toMatchObject({ sent: 1 });
    expect(reminders()).toHaveLength(1);
  });
});
