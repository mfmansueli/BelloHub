import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import type { ContactDoc } from '../../src/lib/docs.js';
import { emailHashOf, phoneHashOf } from '../../src/lib/emailProof.js';
import { refs } from '../../src/lib/store.js';
import { respondBookingRequest } from '../../src/owner/respondBookingRequest.js';
import { setOnlineBookingStopped } from '../../src/owner/setOnlineBookingStopped.js';
import { checkBookingGate } from '../../src/public/checkBookingGate.js';
import { sendEmailCode } from '../../src/public/sendEmailCode.js';
import { verifyEmailCode } from '../../src/public/verifyEmailCode.js';
import { confirmPresence } from '../../src/token/confirmPresence.js';
import { ANA, asBooked, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, PEPPER, resetEmulators } from '../support/env.js';
import { captureWorld, ownerContext, restoreWorld, seedProfessional } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// D82 (SEC-05): a phone typed on the booking page is a hint, never an identity. Only an SMS code proves a phone; an
// e-mail code or a trusted device proves an address, which counts for a client only once it is one proven for her. No
// answer on the page may tell a visitor anything about the person behind a number.

const env = createTestEnv();
let pro: Professional;
let world: World;
const ANA_MAIL = 'ana@example.com';
const STRANGER = 'stranger@example.com';
const SLOTS = ['2026-10-02T12:00:00.000Z', '2026-10-02T14:00:00.000Z', '2026-10-02T17:00:00.000Z', '2026-10-02T19:00:00.000Z', '2026-10-03T13:00:00.000Z'];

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

async function emailProof(email: string): Promise<string> {
  env.clock.advance(31_000);
  await env.call(sendEmailCode, { slug: pro.slug, email, locale: 'pt-BR', purpose: 'booking' }, { ip: '198.51.100.40' });
  const code = /\b(\d{6})\b/.exec(env.mail.sent.at(-1)?.text ?? '')?.[1] ?? '';
  return ((await env.call(verifyEmailCode, { slug: pro.slug, email, code, purpose: 'booking' }, { ip: '198.51.100.40' })) as { proof: string }).proof;
}

/** Ana books by SMS (her phone proven), so she is one of the professional's clients. */
async function anaIsAClient(): Promise<void> {
  expect((await book(env, pro, { client: ANA, startsAt: SLOTS[0] })).status).toBe('confirmed');
}

const byCode = async (email: string, startsAt: string) =>
  book(env, pro, { client: { ...ANA, email }, startsAt, verification: { method: 'email', proof: await emailProof(email) }, ip: '198.51.100.41' });
const contact = async () =>
  (await refs(env.deps.db).contact(pro.uid, phoneHashOf(PEPPER, ANA.phone)).get()).data() as ContactDoc;
const requireApproval = () => refs(env.deps.db).profile(pro.slug).update({ 'booking.requiresApproval': true });

describe('a typed phone is a hint, never an identity (D82)', () => {
  it('answers a stranger who typed a client\'s phone as a new client, and flags the booking for her', async () => {
    await anaIsAClient();
    await requireApproval();

    const stranger = asBooked(await byCode(STRANGER, SLOTS[1] ?? ''));
    expect(stranger.status).toBe('pendingApproval');
    expect(stranger.approval).toBe('newClient');
    expect((await bookingDoc(env, stranger.bookingId)).phoneUnproven).toBe(true);
    // The same phone, proven by SMS, is her client: confirmed, no flag.
    const ana = asBooked(await book(env, pro, { client: ANA, startsAt: SLOTS[2] }));
    expect(ana.status).toBe('confirmed');
    expect((await bookingDoc(env, ana.bookingId)).phoneUnproven).toBeUndefined();
  });

  it('knows a client by an address proven for her: the one that made her the client, then the next time', async () => {
    expect((await byCode(ANA_MAIL, SLOTS[0] ?? '')).status).toBe('confirmed');
    expect((await contact()).emailHashes).toEqual([emailHashOf(PEPPER, ANA_MAIL)]);
    await requireApproval();

    const again = asBooked(await byCode(ANA_MAIL, SLOTS[1] ?? ''));
    expect(again.status).toBe('confirmed');
    expect((await bookingDoc(env, again.bookingId)).phoneUnproven).toBeUndefined();
    // A stranger's own address does not join her record.
    await byCode(STRANGER, SLOTS[2] ?? '');
    expect((await contact()).emailHashes).toEqual([emailHashOf(PEPPER, ANA_MAIL)]);
  });

  it('adds the address when she approves the request, so the client is known next time', async () => {
    await anaIsAClient();
    await requireApproval();
    const request = asBooked(await byCode(ANA_MAIL, SLOTS[1] ?? ''));
    expect(request.status).toBe('pendingApproval');

    await env.call(respondBookingRequest, { bookingId: request.bookingId, decision: 'approve' }, ownerContext(pro.uid));
    expect((await contact()).emailHashes).toEqual([emailHashOf(PEPPER, ANA_MAIL)]);
    expect((await byCode(ANA_MAIL, SLOTS[2] ?? '')).status).toBe('confirmed');
  });

  it('never tells a visitor that the number is paused, unless the call proves it is the client', async () => {
    await anaIsAClient();
    await env.call(setOnlineBookingStopped, { phone: ANA.phone, stopped: true }, ownerContext(pro.uid));

    const stranger = await byCode(STRANGER, SLOTS[1] ?? '');
    expect(stranger.status).not.toBe('paused');
    expect((await bookingDoc(env, asBooked(stranger).bookingId)).phoneUnproven).toBe(true);
    expect((await book(env, pro, { client: ANA, startsAt: SLOTS[2] })).status).toBe('paused');
  });

  it('does not count a known phone again or hold it behind the plan when it is unproven', async () => {
    await anaIsAClient();
    const count = async () => ((await refs(env.deps.db).account(pro.uid).get()).data() as { registrations: { count: number } }).registrations.count;
    const before = await count();
    await refs(env.deps.db).account(pro.uid).update({ holdNewClients: true });

    const stranger = asBooked(await byCode(STRANGER, SLOTS[1] ?? ''));
    expect(stranger.status).toBe('pendingApproval');
    expect(stranger.approval).toBe('newClient');
    expect((await bookingDoc(env, stranger.bookingId)).pendingReason).toBe('newClient');
    expect(await count()).toBe(before);
  });

  it('answers the booking gate only for a device whose address is proven for the client', async () => {
    await anaIsAClient();
    // A stranger with her phone and his own address gets a device token for that page...
    const stranger = asBooked(await byCode(STRANGER, SLOTS[1] ?? ''));
    expect(stranger.deviceToken).toBeDefined();
    await env.call(setOnlineBookingStopped, { phone: ANA.phone, stopped: true }, ownerContext(pro.uid));

    // ...which tells him nothing about her.
    expect(await env.call(checkBookingGate, { slug: pro.slug, device: { token: stranger.deviceToken ?? '', email: STRANGER } })).toEqual({ paused: false });
  });

  it('lets a manage link fill in a missing address, never replace one', async () => {
    const booked = asBooked(await byCode(ANA_MAIL, SLOTS[0] ?? ''));

    const answer = await env.call(confirmPresence, { token: booked.manageToken, client: { email: STRANGER } });
    expect(answer).toMatchObject({ email: ANA_MAIL });
    const stored = await bookingDoc(env, booked.bookingId);
    expect(stored.client.email).toBe(ANA_MAIL);
    expect(stored.emailHash).toBe(emailHashOf(PEPPER, ANA_MAIL));

    const bySms = asBooked(await book(env, pro, { client: { ...ANA, phone: '+5511955554444' }, startsAt: SLOTS[1] }));
    await env.call(confirmPresence, { token: bySms.manageToken, client: { email: 'filled@example.com' } });
    expect((await bookingDoc(env, bySms.bookingId)).client.email).toBe('filled@example.com');
  });
});
