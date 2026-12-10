import { randomBytes, randomUUID } from 'node:crypto';

import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import { RATE } from '../../src/config/limits.js';
import { invokeUseCase } from '../../src/http/invoke.js';
import { base64url } from '../../src/lib/crypto.js';
import type { BookingDoc } from '../../src/lib/docs.js';
import { consumeRate } from '../../src/lib/rateLimit.js';
import { refs, ts } from '../../src/lib/store.js';
import { cancelBookingByOwner } from '../../src/owner/cancelBookingByOwner.js';
import { deleteClientServerData } from '../../src/owner/deleteClientServerData.js';
import { ensureAccount } from '../../src/owner/ensureAccount.js';
import { getMailboxItem } from '../../src/owner/getMailboxItem.js';
import { mintManageLink } from '../../src/owner/mintManageLink.js';
import { registerDevice } from '../../src/owner/registerDevice.js';
import { registerManualBooking } from '../../src/owner/registerManualBooking.js';
import { createBooking } from '../../src/public/createBooking.js';
import { joinWaitlist } from '../../src/public/joinWaitlist.js';
import { sendEmailCode } from '../../src/public/sendEmailCode.js';
import { submitSealed } from '../../src/public/submitSealed.js';
import { verifyEmailCode } from '../../src/public/verifyEmailCode.js';
import { getBooking } from '../../src/token/getBooking.js';
import { handleInboxItemCreated } from '../../src/triggers/handleInboxItemCreated.js';
import { ANA, BIA, asBooked, book } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { FRIDAY_10, ownerContext, publishProfileWithIntake, SERVICE, seedProfessional } from '../support/seed.js';
import type { Professional } from '../support/seed.js';

// W0 lane 2, the SEC server track (docs/flows/backlog.md SEC-08 to SEC-27, D266-D269): each test pins one fix.

const env = createTestEnv();
let pro: Professional;
const EMAIL = 'ana@example.com';
const owner = () => ownerContext(pro.uid);

beforeAll(async () => {
  await resetEmulators(env, { storage: true });
});

beforeEach(async () => {
  await resetEmulators(env, { storage: true });
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  env.mail.sent.length = 0;
  env.push.calls.length = 0;
  pro = await seedProfessional(env);
});

function envelope(kind: string) {
  return {
    v: 1, suite: 'hpke-x25519-hkdf-sha256-chacha20poly1305', keyId: pro.inboxKey.keyId, kind, itemId: randomUUID(),
    enc: base64url(randomBytes(32)), ct: base64url(randomBytes(600))
  };
}

const codeOf = async (promise: Promise<unknown>): Promise<string> => promise.then(() => 'ok', (error: unknown) => (error as { code: string }).code);
const lastCode = (): string => /\b(\d{6})\b/.exec(env.mail.sent.at(-1)?.text ?? '')?.[1] ?? '';
const send = (purpose: 'booking' | 'find' = 'booking') => env.call(sendEmailCode, { slug: pro.slug, email: EMAIL, locale: 'pt-BR', purpose });
const verify = (code: string, purpose: 'booking' | 'find' = 'booking') =>
  env.call(verifyEmailCode, { slug: pro.slug, email: EMAIL, code, purpose }) as Promise<{ proof: string }>;
const wrong = (code: string): string => String((Number(code) + 1) % 1_000_000).padStart(6, '0');

describe('SEC-09: the mailbox of an unproven request, the check-in window, one ring per burst', () => {
  it('takes no health form or check-in for a WhatsApp request until she approves it, and offers none', async () => {
    await publishProfileWithIntake(env, pro);
    const request = asBooked(await book(env, pro, { client: { ...ANA, email: EMAIL }, verification: { method: 'whatsapp' } }));
    const view = (await env.call(getBooking, { token: request.manageToken })) as { intakeRequired: boolean };
    expect(view.intakeRequired).toBe(false);
    expect(await codeOf(env.call(submitSealed, { token: request.manageToken, envelope: envelope('intake') }))).toBe('BOOKING_NOT_ACTIVE');
    expect(await codeOf(env.call(submitSealed, { token: request.manageToken, envelope: envelope('checkin') }))).toBe('BOOKING_NOT_ACTIVE');
  });

  it('takes a check-in only after the visit, while its page is open', async () => {
    const booked = asBooked(await book(env, pro));
    expect(await codeOf(env.call(submitSealed, { token: booked.manageToken, envelope: envelope('checkin') }))).toBe('BOOKING_NOT_ACTIVE');
    env.clock.set(Date.parse(FRIDAY_10) + 2 * 3_600_000);
    expect(await env.call(submitSealed, { token: booked.manageToken, envelope: envelope('checkin') })).toEqual({ ok: true });
  });

  it('rings once for items that arrive together; the next ones only wake the app, and it rings again later', async () => {
    await env.call(registerDevice, { fcmToken: `fcm-${'a'.repeat(60)}`, platform: 'ios' }, owner());
    await handleInboxItemCreated(env.deps, pro.uid, randomUUID(), 'intake');
    await handleInboxItemCreated(env.deps, pro.uid, randomUUID(), 'intake');
    env.clock.advance(11 * 60_000);
    await handleInboxItemCreated(env.deps, pro.uid, randomUUID(), 'intake');
    expect(env.push.messages().map((message) => message.silent === true)).toEqual([false, true, false]);
  });
});

describe('SEC-11: the waiting list', () => {
  const join = (n: number, overrides: Record<string, unknown> = {}) =>
    env.call(joinWaitlist, {
      slug: pro.slug, name: 'Ana', phone: `+55119${String(87_650_000 + n).padStart(8, '0')}`, locale: 'pt-BR',
      dayFrom: '2026-10-05', dayTo: '2026-10-09', ...overrides
    }, { ip: `198.51.${Math.floor(n / 4)}.${n % 4}` });

  it('reaches no further than her page books, takes about twenty new names a day, and rings once an hour', async () => {
    await env.call(registerDevice, { fcmToken: `fcm-${'b'.repeat(60)}`, platform: 'ios' }, owner());
    expect(await codeOf(join(0, { dayFrom: '2027-06-01', dayTo: '2027-06-05' }))).toBe('INVALID_ARGUMENT');
    for (let n = 1; n <= RATE.waitlistOwnerDay.limit; n += 1) await join(n);
    expect(await codeOf(join(99))).toBe('RATE_LIMITED');
    const waitlist = env.push.messages().filter((message) => message.kind === 'waitlist');
    expect(waitlist.filter((message) => message.silent !== true)).toHaveLength(1);
    expect(waitlist).toHaveLength(RATE.waitlistOwnerDay.limit);
  });
});

describe('SEC-10, SEC-27: the e-mail code and its proof', () => {
  it('keeps the wrong guesses across a new code', async () => {
    await send();
    for (let n = 0; n < 4; n += 1) expect(await codeOf(verify(wrong(lastCode())))).toBe('INVALID_CODE');
    env.clock.advance(31_000);
    await send();
    const code = lastCode();
    expect(await codeOf(verify(wrong(code)))).toBe('INVALID_CODE');
    // The fifth wrong guess used the code up, although it was new.
    expect(await codeOf(verify(code))).toBe('INVALID_CODE');
  });

  it('locks the address for the day after ten wrong guesses, whatever the number of codes', async () => {
    for (let round = 0; round < 2; round += 1) {
      // An hour apart: the per-hour limit on tries is not what is tested here.
      env.clock.advance(61 * 60_000);
      await send();
      for (let n = 0; n < 5; n += 1) await codeOf(verify(wrong(lastCode())));
    }
    env.clock.advance(61 * 60_000);
    await send();
    expect(await codeOf(verify(lastCode()))).toBe('INVALID_CODE');
    env.clock.advance(86_400_000);
    await send();
    expect((await verify(lastCode())).proof).toHaveLength(22);
  });

  it('keeps a code for finding bookings apart from a booking code, and its proof never books', async () => {
    await send('booking');
    const bookingCode = lastCode();
    await send('find');
    const findProof = (await verify(lastCode(), 'find')).proof;
    expect((await verify(bookingCode, 'booking')).proof).toHaveLength(22);
    const outcome = env.call(createBooking, {
      slug: pro.slug, serviceId: SERVICE.glowFacial, startsAt: FRIDAY_10,
      client: { name: ANA.name, phone: ANA.phone, email: EMAIL, locale: 'pt-BR' },
      verification: { method: 'email', proof: findProof }, idempotencyKey: randomUUID()
    });
    expect(await codeOf(outcome)).toBe('VERIFICATION_FAILED');
  });
});

describe('SEC-27: sliding windows', () => {
  it('lets no more than the limit through around the edge of a window, and frees room as the last window fades', async () => {
    const rate = { limit: 4, windowSeconds: 3600 };
    const windowStart = Math.ceil(env.clock.now() / 3_600_000) * 3_600_000;
    env.clock.set(windowStart - 60_000);
    for (let n = 0; n < 4; n += 1) await consumeRate(env.deps, 'probe', 'subject', rate);
    // A fixed window let four more through a minute later; the sliding window lets none.
    env.clock.set(windowStart + 60_000);
    expect(await codeOf(consumeRate(env.deps, 'probe', 'subject', rate))).toBe('RATE_LIMITED');
    // A quarter into the new window the old one counts just under three: one more fits, a second does not.
    env.clock.set(windowStart + 15 * 60_000 + 1000);
    await consumeRate(env.deps, 'probe', 'subject', rate);
    expect(await codeOf(consumeRate(env.deps, 'probe', 'subject', rate))).toBe('RATE_LIMITED');
  });
});

describe('SEC-17, SEC-19: registerManualBooking', () => {
  const manual = (appointmentId: string, who = owner()) =>
    env.call(registerManualBooking, {
      appointmentId, serviceName: 'Glow Facial', startsAt: '2026-10-02T13:00:00.000Z', endsAt: '2026-10-02T14:00:00.000Z',
      timeZoneID: 'America/Sao_Paulo', client: { name: BIA.name, phone: BIA.phone }
    }, who);

  it('answers NOT_FOUND for another professional\'s booking and rewrites only a live one', async () => {
    const other = await seedProfessional(env, { uid: 'pro-other', slug: 'outra' });
    const theirs = randomUUID();
    await manual(theirs, ownerContext(other.uid));
    expect(await codeOf(manual(theirs))).toBe('NOT_FOUND');

    const mine = randomUUID();
    await manual(mine);
    await env.call(cancelBookingByOwner, { bookingId: mine.toLowerCase() }, owner());
    expect(await codeOf(manual(mine))).toBe('BOOKING_NOT_ACTIVE');
  });

  it('stores the timing like a new booking and records the handed-out links as audit kinds only', async () => {
    const id = randomUUID();
    await manual(id);
    await env.call(registerManualBooking, {
      appointmentId: id, serviceName: 'Glow Facial', startsAt: '2026-10-02T13:00:00.000Z', endsAt: '2026-10-02T14:00:00.000Z',
      timeZoneID: 'America/Sao_Paulo', client: { name: BIA.name, phone: BIA.phone }, serviceMinutes: 60,
      timing: { prepMinutes: 0, cleanupMinutes: 10, processingStartMinutes: 0, processingMinutes: 0 }
    }, owner());
    const stored = (await refs(env.deps.db).booking(id.toLowerCase()).get()).data() as BookingDoc;
    expect(stored).toMatchObject({ cleanupMinutes: 10 });
    expect(stored).not.toHaveProperty('prepMinutes');
    expect(stored).not.toHaveProperty('processingMinutes');

    env.clock.advance(31 * 60_000);
    await env.call(mintManageLink, { bookingId: id.toLowerCase() }, owner());
    const kinds = (await refs(env.deps.db).audits().get()).docs.map((doc) => (doc.data() as { kind: string }).kind);
    expect(kinds.filter((kind) => kind === 'manualBookingRegistered')).toHaveLength(2);
    expect(kinds).toContain('manageLinkMinted');
    const raw = JSON.stringify((await refs(env.deps.db).audits().get()).docs.map((doc) => doc.data()));
    expect(raw).not.toContain(id.toLowerCase());
    expect(raw).not.toContain(BIA.phone);
  });
});

describe('SEC-18, SEC-20, SEC-08: owner calls', () => {
  it('makes no new account for a sign-in that was deleted', async () => {
    // Straight through the gate, not `env.call`: the test env would sign the uid up again first.
    await env.deps.auth.createUser({ uid: 'pro-gone' }).catch(() => undefined);
    await env.deps.auth.deleteUser('pro-gone');
    const replayed = invokeUseCase(env.deps, ensureAccount, { data: { countryCode: 'BR', locale: 'pt-BR' }, uid: 'pro-gone', appCheck: true, ipHash: 'ip' });
    expect(await codeOf(replayed)).toBe('UNAUTHENTICATED');
    expect((await refs(env.deps.db).account('pro-gone').get()).exists).toBe(false);
  });

  it('hands out no envelope whose stored shape is wrong', async () => {
    const itemId = randomUUID();
    await refs(env.deps.db).inboxItem(pro.uid, itemId).set({
      ownerUid: pro.uid, kind: 'intake', keyId: pro.inboxKey.keyId, sizeBytes: 3, ctHash: 'x', createdAt: ts(env.clock.now()),
      expiresAt: ts(env.clock.now() + 86_400_000), envelope: { v: 1, kind: 'intake', ct: 'not an envelope' }
    });
    expect(await codeOf(env.call(getMailboxItem, { itemId }, owner()))).toBe('NOT_FOUND');
  });

  it('limits client deletions on their own', async () => {
    for (let n = 0; n < RATE.deleteClientOwner.limit; n += 1) {
      await env.call(deleteClientServerData, { bookingIds: [randomUUID()] }, owner());
    }
    expect(await codeOf(env.call(deleteClientServerData, { bookingIds: [randomUUID()] }, owner()))).toBe('RATE_LIMITED');
  });
});

