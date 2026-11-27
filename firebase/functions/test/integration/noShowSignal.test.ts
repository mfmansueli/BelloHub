import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import { runCleanup } from '../../src/jobs/cleanup.js';
import { bookingAttemptId } from '../../src/lib/bookingAttempts.js';
import type { BookingAttemptDoc } from '../../src/lib/docs.js';
import { refs, ts } from '../../src/lib/store.js';
import { deleteClientServerData } from '../../src/owner/deleteClientServerData.js';
import { markNoShow } from '../../src/owner/markNoShow.js';
import { setOnlineBookingStopped } from '../../src/owner/setOnlineBookingStopped.js';
import { ANA, asBooked, BIA, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { captureWorld, ownerContext, restoreWorld, seedProfessional } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// JOURNEY-07 (SV-03): the signal a client at her no-show limit leaves when she books or tries to; and J4 step 6
// (SV-04): deleting a client tells that client about the visits that disappear with the data.
const env = createTestEnv();
let pro: Professional;
let world: World;
const HOUR = 3_600_000;
const DAY = 24 * HOUR;

beforeAll(async () => {
  await resetEmulators(env);
  pro = await seedProfessional(env);
  world = await captureWorld(env, pro);
});

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  env.mail.sent.length = 0;
  env.push.calls.length = 0;
  await restoreWorld(env, world);
  await refs(env.deps.db).devices(pro.uid).doc('phone-1').set({ fcmToken: 'f'.repeat(40), platform: 'ios', lastSeenAt: ts(0) });
});

const owner = () => ownerContext(pro.uid);

/** Ana is a client with three missed visits: her no-show limit (3) is reached. */
async function anaAtTheLimit(): Promise<string> {
  const done = asBooked(await book(env, pro, { startsAt: '2026-10-02T12:00:00.000Z' }));
  const hash = (await bookingDoc(env, done.bookingId)).phoneHash;
  const marks = [1, 2, 3].map((n) => ({ id: `m${n}`, at: ts(Date.parse('2026-09-01T12:00:00.000Z') + n), kind: 'noShow' as const }));
  await refs(env.deps.db).contact(pro.uid, hash).update({ marks });
  env.push.calls.length = 0;
  return hash;
}

async function attempt(hash: string): Promise<BookingAttemptDoc | undefined> {
  return (await refs(env.deps.db).bookingAttempt(bookingAttemptId(pro.uid, hash)).get()).data() as BookingAttemptDoc | undefined;
}

const attemptPushes = () => env.push.messages().filter((message) => message.kind === 'bookingAttempt');

describe('a booking at the no-show limit (SV-03)', () => {
  it('carries noShowLimitReached when she only wants to be told, and nothing below the limit', async () => {
    const first = asBooked(await book(env, pro, { startsAt: '2026-10-02T19:00:00.000Z', client: BIA }));
    expect((await bookingDoc(env, first.bookingId)).noShowLimitReached).toBeUndefined();

    await anaAtTheLimit();
    await refs(env.deps.db).availability(pro.uid).update({ 'noShow.action': 'tell' });
    const atLimit = asBooked(await book(env, pro, { startsAt: '2026-10-02T17:00:00.000Z' }));
    expect(atLimit.status).toBe('confirmed');
    expect((await bookingDoc(env, atLimit.bookingId)).noShowLimitReached).toBe(true);
    // The push stays the generic booking push: the lock screen never says why.
    expect(attemptPushes()).toHaveLength(0);
  });

  it('carries it on a request when she approves each booking at the limit', async () => {
    await anaAtTheLimit();
    await refs(env.deps.db).availability(pro.uid).update({ 'noShow.action': 'approveNewBookings' });
    const request = asBooked(await book(env, pro, { startsAt: '2026-10-02T17:00:00.000Z' }));
    expect(request.status).toBe('pendingApproval');
    const stored = await bookingDoc(env, request.bookingId);
    expect(stored.pendingReason).toBe('noShowLimit');
    expect(stored.noShowLimitReached).toBe(true);
  });

  it('is never set when her no-show protection is off', async () => {
    await anaAtTheLimit();
    await refs(env.deps.db).availability(pro.uid).update({ 'noShow.isOn': false });
    const booked = asBooked(await book(env, pro, { startsAt: '2026-10-02T17:00:00.000Z' }));
    expect((await bookingDoc(env, booked.bookingId)).noShowLimitReached).toBeUndefined();
  });
});

describe('a paused client tries to book (SV-03)', () => {
  it('leaves one note per client, pushes once a day, and the page answer stays "paused"', async () => {
    const hash = await anaAtTheLimit();
    await refs(env.deps.db).availability(pro.uid).update({ 'noShow.action': 'pauseOnline' });

    expect(await book(env, pro, { startsAt: '2026-10-02T17:00:00.000Z' })).toEqual({ status: 'paused', cause: 'noShows' });
    const first = await attempt(hash);
    expect(first).toMatchObject({ ownerUid: pro.uid, client: { name: ANA.name, phone: ANA.phone }, cause: 'noShows', serviceName: 'Glow Facial', attempts: 1 });
    expect(first?.startsAt.toMillis()).toBe(Date.parse('2026-10-02T17:00:00.000Z'));
    expect(attemptPushes()).toEqual([{ kind: 'bookingAttempt', id: bookingAttemptId(pro.uid, hash) }]);

    env.clock.advance(2 * HOUR);
    await book(env, pro, { startsAt: '2026-10-02T18:00:00.000Z' });
    expect((await attempt(hash))?.attempts).toBe(2);
    expect(attemptPushes()).toHaveLength(1);

    env.clock.advance(DAY);
    await book(env, pro, { startsAt: '2026-10-03T18:00:00.000Z' });
    expect((await attempt(hash))?.attempts).toBe(3);
    expect(attemptPushes()).toHaveLength(2);
    // Somebody else is not paused and leaves nothing.
    asBooked(await book(env, pro, { client: BIA, startsAt: '2026-10-02T21:00:00.000Z' }));
    expect((await refs(env.deps.db).bookingAttempts().where('ownerUid', '==', pro.uid).get()).size).toBe(1);
  });

  it('says "stopped" for a client she stopped by hand, and goes when she turns online booking back on', async () => {
    const hash = (await bookingDoc(env, asBooked(await book(env, pro, { startsAt: '2026-10-02T12:00:00.000Z' })).bookingId)).phoneHash;
    await env.call(setOnlineBookingStopped, { phone: ANA.phone, stopped: true }, owner());

    expect(await book(env, pro, { startsAt: '2026-10-02T17:00:00.000Z' })).toEqual({ status: 'paused' });
    expect((await attempt(hash))?.cause).toBe('stopped');

    await env.call(setOnlineBookingStopped, { phone: ANA.phone, stopped: false }, owner());
    expect(await attempt(hash)).toBeUndefined();
  });

  it('goes when she starts the count again', async () => {
    const hash = await anaAtTheLimit();
    await refs(env.deps.db).availability(pro.uid).update({ 'noShow.action': 'pauseOnline' });
    await book(env, pro, { startsAt: '2026-10-02T17:00:00.000Z' });
    expect(await attempt(hash)).toBeDefined();

    await env.call(markNoShow, { phone: ANA.phone, action: 'reset' }, owner());
    expect(await attempt(hash)).toBeUndefined();
  });

  it('leaves nothing for a try with no proof (Confirm on WhatsApp) or a page paused for everyone', async () => {
    // D82: a WhatsApp request proves no phone, so the page answers as for anyone (a request she confirms); her app sees
    // the limit on the request.
    const hash = await anaAtTheLimit();
    await refs(env.deps.db).availability(pro.uid).update({ 'noShow.action': 'pauseOnline' });
    await refs(env.deps.db).profile(pro.slug).update({ whatsappE164: '+5511900000000' });
    const unproven = await book(env, pro, { startsAt: '2026-10-02T17:00:00.000Z', verification: { method: 'whatsapp' }, client: { ...ANA, email: 'ana@example.com' } });
    expect(unproven.status).toBe('pendingApproval');
    expect(unproven).not.toHaveProperty('cause');
    const request = await bookingDoc(env, asBooked(unproven).bookingId);
    expect(request.noShowLimitReached).toBe(true);
    expect(request.phoneUnproven).toBe(true);
    expect(await attempt(hash)).toBeUndefined();

    await refs(env.deps.db).profile(pro.slug).update({ 'booking.acceptingBookings': false });
    expect((await book(env, pro, { startsAt: '2026-10-02T18:00:00.000Z' })).status).toBe('paused');
    expect(await attempt(hash)).toBeUndefined();
    expect(attemptPushes()).toHaveLength(0);
  });

  it('is removed by the cleanup job 30 days after the last try', async () => {
    const hash = await anaAtTheLimit();
    await refs(env.deps.db).availability(pro.uid).update({ 'noShow.action': 'pauseOnline' });
    await book(env, pro, { startsAt: '2026-10-02T17:00:00.000Z' });

    await runCleanup(env.deps, env.clock.now() + 29 * DAY);
    expect(await attempt(hash)).toBeDefined();
    const report = await runCleanup(env.deps, env.clock.now() + 31 * DAY);
    expect(report.attempts).toBe(1);
    expect(await attempt(hash)).toBeUndefined();
  });
});

describe('deleting a client tells the client about the visits that go (SV-04, J4 step 6)', () => {
  it('e-mails a cancellation for a visit still to come, nothing for a past one, and removes the note of a try', async () => {
    const withEmail = { ...ANA, email: 'ana@example.com' };
    const past = asBooked(await book(env, pro, { startsAt: '2026-10-02T12:00:00.000Z', client: withEmail }));
    const ahead = asBooked(await book(env, pro, { startsAt: '2026-10-09T12:00:00.000Z', client: withEmail }));
    const hash = (await bookingDoc(env, ahead.bookingId)).phoneHash;
    await refs(env.deps.db).bookingAttempt(bookingAttemptId(pro.uid, hash)).set({ ownerUid: pro.uid });
    env.clock.set(Date.parse(past.endsAt) + HOUR);
    env.mail.sent.length = 0;

    await env.call(deleteClientServerData, { phone: ANA.phone }, owner());

    expect(env.mail.sent).toHaveLength(1);
    expect(env.mail.sent[0]?.to).toBe('ana@example.com');
    expect(env.mail.sent[0]?.subject).toContain('cancelado');
    // Her booking page, never the personal link that stops working with the deletion.
    expect(env.mail.sent[0]?.text).not.toMatch(/\/m\/[A-Za-z0-9_-]{22}/);
    expect((await refs(env.deps.db).booking(ahead.bookingId).get()).exists).toBe(false);
    expect(await attempt(hash)).toBeUndefined();
  });

  it('declines a request still waiting for her, and sends nothing to a client with no e-mail', async () => {
    await refs(env.deps.db).profile(pro.slug).update({ 'booking.requiresApproval': true });
    const request = asBooked(await book(env, pro, { startsAt: '2026-10-09T12:00:00.000Z', client: { ...BIA, email: 'bia@example.com' } }));
    expect(request.status).toBe('pendingApproval');
    asBooked(await book(env, pro, { startsAt: '2026-10-09T14:00:00.000Z' }));
    env.mail.sent.length = 0;

    await env.call(deleteClientServerData, { phone: BIA.phone }, owner());
    await env.call(deleteClientServerData, { phone: ANA.phone }, owner());

    expect(env.mail.sent).toHaveLength(1);
    expect(env.mail.sent[0]?.to).toBe('bia@example.com');
  });
});
