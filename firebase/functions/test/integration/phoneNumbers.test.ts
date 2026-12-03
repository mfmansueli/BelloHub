import { randomUUID } from 'node:crypto';

import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import type { AnyUseCase } from '../../src/app/UseCase.js';
import { reminderDueAt, runReminders } from '../../src/jobs/sendReminders.js';
import { base64url } from '../../src/lib/crypto.js';
import type { ContactDoc } from '../../src/lib/docs.js';
import { phoneHashOf } from '../../src/lib/emailProof.js';
import { refs } from '../../src/lib/store.js';
import { deleteClientServerData } from '../../src/owner/deleteClientServerData.js';
import { markNoShow } from '../../src/owner/markNoShow.js';
import { publishPortal } from '../../src/owner/publishPortal.js';
import { publishProfile } from '../../src/owner/publishProfile.js';
import { registerManualBooking } from '../../src/owner/registerManualBooking.js';
import { reserveRegistration } from '../../src/owner/reserveRegistration.js';
import { setOnlineBookingStopped } from '../../src/owner/setOnlineBookingStopped.js';
import { createBooking } from '../../src/public/createBooking.js';
import { findBookings } from '../../src/public/findBookings.js';
import { getPublicPage } from '../../src/public/getPublicPage.js';
import { joinWaitlist } from '../../src/public/joinWaitlist.js';
import { cancelBooking } from '../../src/token/cancelBooking.js';
import { confirmPresence } from '../../src/token/confirmPresence.js';
import { getBooking } from '../../src/token/getBooking.js';
import { rebook } from '../../src/token/rebook.js';
import { ANA, asBooked, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, PEPPER, resetEmulators } from '../support/env.js';
import { everything } from '../support/everything.js';
import { captureWorld, mariaProfile, ownerContext, restoreWorld, seedProfessional, SERVICE } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// The phone plan on the server (P5.1, P7.4, P7.5, P9.4): a number given now is checked and never repaired, and a number
// stored before the check keeps working everywhere. Every number here is made up.

const env = createTestEnv();
let pro: Professional;
let world: World;
/** A number stored before the check: the right shape, a code no country uses. A public page refuses it now. */
const OLD = '+99912345678';
const START = '2026-10-03T13:00:00.000Z';
const END = '2026-10-03T14:00:00.000Z';
const LATER = '2026-10-03T17:00:00.000Z';
const REFUSED = ['+55 11 98765-4321', '11987654321', '5511987654321', '+5511987654321 ', '+0123456789', OLD, '+80012345678', '+112', 5511987654321];

beforeAll(async () => {
  await resetEmulators(env);
  pro = await seedProfessional(env);
  world = await captureWorld(env, pro);
});

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  env.mail.sent.length = 0;
  env.logs.entries.length = 0;
  await restoreWorld(env, world);
});

const owner = () => ownerContext(pro.uid);
const contactOf = async (phone: string) =>
  (await refs(env.deps.db).contact(pro.uid, phoneHashOf(PEPPER, phone)).get()).data() as ContactDoc | undefined;

const waitlistRequest = (phone: unknown) => ({ slug: pro.slug, name: 'Paula', phone, locale: 'pt-BR', dayFrom: '2026-10-03', dayTo: '2026-10-05' });
const bookingRequest = (phone: unknown, idempotencyKey: string = randomUUID()) => ({
  slug: pro.slug,
  serviceId: SERVICE.glowFacial,
  startsAt: START,
  client: { name: 'Ana Costa', phone, locale: 'pt-BR' },
  verification: { method: 'phone', idToken: env.phoneToken(String(phone)) },
  idempotencyKey
});

/** A visit she added by hand for a client with `phone`, with the client's own link. */
async function manual(phone: string, startsAt = START, endsAt = END): Promise<{ bookingId: string; token: string }> {
  const result = (await env.call(
    registerManualBooking,
    {
      appointmentId: randomUUID(), serviceId: SERVICE.glowFacial, serviceName: 'Glow Facial', serviceMinutes: 60, startsAt, endsAt,
      timeZoneID: 'America/Sao_Paulo', client: { name: 'Olga', phone, email: 'olga@example.com', locale: 'pt-BR' }
    },
    owner()
  )) as { bookingId: string; url: string };
  return { bookingId: result.bookingId, token: result.url.split('/m/')[1] ?? '' };
}

async function refusal(useCase: AnyUseCase, data: unknown): Promise<unknown> {
  return env.call(useCase, data).then(
    () => 'accepted',
    (error: unknown) => ({ code: (error as { code: string }).code, details: (error as { details: unknown }).details })
  );
}

describe('a number given on a public page', () => {
  it('is refused with the field and nothing else, and the refusal writes and logs nothing of it', async () => {
    const { token } = await manual(ANA.phone);
    const before = await everything(env.deps.db);
    env.logs.entries.length = 0;

    for (const phone of REFUSED) {
      expect(await refusal(createBooking, bookingRequest(phone)), String(phone)).toEqual({ code: 'INVALID_ARGUMENT', details: { fields: ['client.phone'] } });
      expect(await refusal(joinWaitlist, waitlistRequest(phone)), String(phone)).toEqual({ code: 'INVALID_ARGUMENT', details: { fields: ['phone'] } });
      expect(await refusal(confirmPresence, { token, client: { phone } }), String(phone)).toEqual({ code: 'INVALID_ARGUMENT', details: { fields: ['client.phone'] } });
    }

    expect(await everything(env.deps.db)).toEqual(before);
    const logged = JSON.stringify(env.logs.entries);
    expect(env.logs.entries).toHaveLength(REFUSED.length * 3);
    for (const phone of REFUSED) expect(logged).not.toContain(String(phone));
    expect(logged).not.toContain('987654321');
  });

  it('gets the same answer whether or not it belongs to a client', async () => {
    await manual(OLD);
    await env.call(setOnlineBookingStopped, { phone: OLD, stopped: true }, owner());

    for (const useCase of [createBooking, joinWaitlist]) {
      const request = useCase === createBooking ? bookingRequest : waitlistRequest;
      expect(await refusal(useCase, request(OLD))).toEqual(await refusal(useCase, request('+99987654321')));
    }
    // A good number: the waitlist says the same for a client she stopped and for a stranger.
    await manual(ANA.phone, LATER, '2026-10-03T18:00:00.000Z');
    await env.call(setOnlineBookingStopped, { phone: ANA.phone, stopped: true }, owner());
    expect(await env.call(joinWaitlist, waitlistRequest(ANA.phone))).toEqual(await env.call(joinWaitlist, waitlistRequest('+5511955550000')));
  });

  it('is stored and hashed byte for byte, zeros included', async () => {
    const phone = '+390612345678';
    const booked = asBooked(await book(env, pro, { client: { ...ANA, phone } }));

    expect(await bookingDoc(env, booked.bookingId)).toMatchObject({ client: { phone }, phoneHash: phoneHashOf(PEPPER, phone) });
  });

  it('fills a missing phone of a visit, never replaces one (D82)', async () => {
    const { bookingId, token } = await manual(ANA.phone);
    await refs(env.deps.db).booking(bookingId).update({ 'client.phone': '', phoneHash: '' });

    expect(await refusal(confirmPresence, { token, client: { phone: OLD } })).toMatchObject({ code: 'INVALID_ARGUMENT' });
    expect((await bookingDoc(env, bookingId)).client.phone).toBe('');
    expect(await env.call(confirmPresence, { token, client: { phone: '+12025550100' } })).toMatchObject({ phone: '+12025550100' });
    await env.call(confirmPresence, { token, client: { phone: '+12025550199' } });
    expect(await bookingDoc(env, bookingId)).toMatchObject({ client: { phone: '+12025550100' }, phoneHash: phoneHashOf(PEPPER, '+12025550100') });
  });
});

describe('retries and duplicates', () => {
  it('a retry with the same number is the same booking, another number is a conflict, another format is refused', async () => {
    const key = randomUUID();
    const first = asBooked(await book(env, pro, { idempotencyKey: key }));

    expect(asBooked(await book(env, pro, { idempotencyKey: key })).bookingId).toBe(first.bookingId);
    await expect(book(env, pro, { idempotencyKey: key, client: { ...ANA, phone: '+5511955550000' } })).rejects.toMatchObject({ code: 'CONFLICT' });
    await expect(book(env, pro, { idempotencyKey: key, client: { ...ANA, phone: '+55 11 98765-4321' } })).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    expect(asBooked(await book(env, pro, { idempotencyKey: key })).bookingId).toBe(first.bookingId);
    expect((await refs(env.deps.db).bookings().get()).size).toBe(1);
  });

  it('the same person, service and days on the waitlist is one entry', async () => {
    for (let time = 0; time < 2; time += 1) await env.call(joinWaitlist, waitlistRequest(ANA.phone));
    await expect(env.call(joinWaitlist, waitlistRequest('+55 11 98765 4321'))).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });

    expect((await refs(env.deps.db).waitlist().get()).size).toBe(1);
  });
});

describe('a number stored before the check', () => {
  it('still opens, confirms, reminds, books again and cancels by the client\'s own link', async () => {
    const { bookingId, token } = await manual(OLD);

    expect(await env.call(getBooking, { token })).toMatchObject({ bookingId, contact: { hasPhone: true } });
    expect(await env.call(confirmPresence, { token })).toMatchObject({ phone: OLD });
    expect(await runReminders(env.deps, reminderDueAt(Date.parse(START), 'America/Sao_Paulo', 18))).toMatchObject({ sent: 1, failed: 0 });
    const again = asBooked((await env.call(rebook, { token, startsAt: LATER, idempotencyKey: randomUUID() })) as never);
    const found = (await env.call(findBookings, { slug: pro.slug, phone: OLD, verification: { method: 'phone', idToken: env.phoneToken(OLD) } })) as { bookings: unknown[] };
    expect(found.bookings).toHaveLength(2);
    expect(await env.call(cancelBooking, { token: again.manageToken })).toMatchObject({ status: 'cancelled' });
    // Nothing rewrote it on the way.
    for (const id of [bookingId, again.bookingId]) expect(await bookingDoc(env, id)).toMatchObject({ client: { phone: OLD }, phoneHash: phoneHashOf(PEPPER, OLD) });
  });

  it('still counts once, is marked, stopped and started again by her', async () => {
    const clientId = randomUUID();
    expect(await env.call(reserveRegistration, { clientId, phone: OLD }, owner())).toMatchObject({ alreadyCounted: false, count: 1 });
    expect(await env.call(reserveRegistration, { clientId: randomUUID(), phone: OLD }, owner())).toMatchObject({ alreadyCounted: true, count: 1 });

    const mark = { phone: OLD, markId: randomUUID(), markedAt: '2026-09-30T13:00:00.000Z' };
    expect(await env.call(markNoShow, { ...mark, action: 'mark' }, owner())).toEqual({ counted: 1 });
    expect(await env.call(markNoShow, { ...mark, action: 'unmark' }, owner())).toEqual({ counted: 0 });
    for (const stopped of [true, false]) {
      await env.call(setOnlineBookingStopped, { phone: OLD, stopped }, owner());
      expect((await contactOf(OLD))?.onlineBookingStopped).toBe(stopped);
    }
  });

  it('still books from the portal and stays on her page as the WhatsApp number', async () => {
    const token = base64url(Buffer.from('0123456789abcdef'));
    await env.call(
      publishPortal,
      {
        token, clientRef: randomUUID(),
        content: { clientName: 'Olga', past: [], aftercare: [], products: [], rebook: { serviceId: SERVICE.glowFacial, addOnIds: [], client: { name: 'Olga', phone: OLD, locale: 'pt-BR' } } }
      },
      owner()
    );
    const booked = asBooked((await env.call(rebook, { token, startsAt: START, idempotencyKey: randomUUID() })) as never);
    expect((await bookingDoc(env, booked.bookingId)).client.phone).toBe(OLD);

    await env.call(publishProfile, { profile: mariaProfile(pro.inboxKey, { whatsappE164: OLD }) }, owner());
    expect(await env.call(getPublicPage, { slug: pro.slug })).toMatchObject({ profile: { whatsappE164: OLD } });
  });

  it('is still deleted, with everything kept under it', async () => {
    const { bookingId } = await manual(OLD);
    await env.call(setOnlineBookingStopped, { phone: OLD, stopped: true }, owner());

    expect(await env.call(deleteClientServerData, { phone: OLD }, owner())).toMatchObject({ deleted: { bookings: 1, contacts: 1 } });
    expect(await bookingDoc(env, bookingId)).toBeUndefined();
    expect(await contactOf(OLD)).toBeUndefined();
  });
});
