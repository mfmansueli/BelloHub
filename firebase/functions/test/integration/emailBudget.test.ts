import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import { sendBookingEmail } from '../../src/lib/bookingEmails.js';
import type { BookingDoc } from '../../src/lib/docs.js';
import { ms, refs } from '../../src/lib/store.js';
import { moveBookingByOwner } from '../../src/owner/moveBookingByOwner.js';
import { updateBookingByOwner } from '../../src/owner/updateBookingByOwner.js';
import { sendEmailCode } from '../../src/public/sendEmailCode.js';
import { ANA, asBooked, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { captureWorld, ownerContext, restoreWorld, seedProfessional } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// SEC-01: Resend's free plan sends 100 e-mails a day for the whole project (D77). One script or one signed-in account
// must not be able to spend them all, and the codes clients need to book keep a share of their own.

const env = createTestEnv();
const LEADER = String.fromCharCode(0x2024);
const CLIENT = { ...ANA, email: 'ana@example.com' };
let pro: Professional;
let world: World;
let booking: BookingDoc;
let bookingId: string;

beforeAll(async () => {
  await resetEmulators(env);
  pro = await seedProfessional(env);
  world = await captureWorld(env, pro);
});

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  env.deps.settings.emailDailyBudget = 100;
  await restoreWorld(env, world);
  bookingId = asBooked(await book(env, pro, { client: CLIENT })).bookingId;
  booking = await bookingDoc(env, bookingId);
  env.mail.sent.length = 0;
  env.logs.entries.length = 0;
});

/** The booking e-mail of the same visit, sent to another address. */
const mailTo = (email: string) => {
  const { emailHash: _ignored, ...rest } = booking;
  return sendBookingEmail(env.deps, { template: 'bookingConfirmed', booking: { ...rest, client: { ...booking.client, email } }, professionalName: 'Maria' });
};
const code = (email: string, ip = '198.51.100.7') =>
  env.call(sendEmailCode, { slug: pro.slug, email, locale: 'pt-BR', purpose: 'booking' }, { ip });
const logged = (event: string) => env.logs.entries.filter((entry) => entry.event === event);

describe('the project e-mail budget (SEC-01)', () => {
  it('lets booking e-mails use only part of the day, so codes still go out', async () => {
    env.deps.settings.emailDailyBudget = 10;
    // The confirmation of the booking made in beforeEach already spent one of the 7 booking e-mails.
    for (let index = 0; index < 6; index += 1) expect(await mailTo(`b${index}@example.com`)).toBe(true);
    expect(await mailTo('b6@example.com')).toBe(false);
    expect(logged('email.budgetReached').map((entry) => entry.fields)).toEqual([{ kind: 'booking' }]);

    for (let index = 0; index < 3; index += 1) await code(`c${index}@example.com`, `198.51.100.${index + 20}`);
    await expect(code('c3@example.com', '198.51.100.30')).rejects.toMatchObject({ code: 'RATE_LIMITED' });
    expect(env.mail.sent).toHaveLength(9);
    expect(logged('email.sent')).toHaveLength(9);
  });

  it('opens again the next day', async () => {
    env.deps.settings.emailDailyBudget = 10;
    for (let index = 0; index < 6; index += 1) await mailTo(`b${index}@example.com`);
    expect(await mailTo('b6@example.com')).toBe(false);

    env.clock.advance(24 * 3_600_000);
    expect(await mailTo('b6@example.com')).toBe(true);
  });

  it('caps what one address receives in a day, of any kind', async () => {
    // The confirmation in beforeEach went to Ana already.
    for (let index = 0; index < 11; index += 1) expect(await mailTo(CLIENT.email)).toBe(true);
    expect(await mailTo(CLIENT.email)).toBe(false);
    expect(logged('email.capped')).toHaveLength(1);
    await expect(code(CLIENT.email)).rejects.toMatchObject({ code: 'RATE_LIMITED' });
    // Someone else is not affected.
    expect(await mailTo('other@example.com')).toBe(true);
  });

  it('caps the booking e-mails of one professional at 30 a day', async () => {
    for (let index = 0; index < 29; index += 1) expect(await mailTo(`p${index}@example.com`)).toBe(true);
    expect(await mailTo('p29@example.com')).toBe(false);
  });

  it('sends nothing for a move to the time the visit already has, or an edit that changes nothing', async () => {
    const owner = ownerContext(pro.uid);
    const startsAt = new Date(ms(booking.startsAt)).toISOString();
    const endsAt = new Date(ms(booking.endsAt)).toISOString();

    expect(await env.call(moveBookingByOwner, { bookingId, startsAt }, owner)).toEqual({ startsAt, endsAt });
    await env.call(updateBookingByOwner, {
      bookingId,
      serviceId: booking.serviceId,
      serviceName: booking.serviceName,
      serviceMinutes: booking.durationMinutes,
      endsAt,
      timing: {
        prepMinutes: booking.prepMinutes ?? 0,
        cleanupMinutes: booking.cleanupMinutes ?? 0,
        processingStartMinutes: booking.processingStartMinutes ?? 0,
        processingMinutes: booking.processingMinutes ?? 0
      }
    }, owner);
    expect(env.mail.sent).toHaveLength(0);
    expect((await bookingDoc(env, bookingId)).manageTokenHashes).toEqual(booking.manageTokenHashes);

    const later = new Date(ms(booking.startsAt) + 2 * 3_600_000).toISOString();
    await env.call(moveBookingByOwner, { bookingId, startsAt: later }, owner);
    expect(env.mail.sent).toHaveLength(1);
  });
});

describe('her free text in e-mails (SEC-01)', () => {
  it('never becomes a link: a web or mail address in her name or a service name is made inert', async () => {
    await refs(env.deps.db).profile(pro.slug).update({ displayName: 'Maria pay at evil.example or a@evil.example' });
    await env.call(sendEmailCode, { slug: pro.slug, email: 'z@example.com', locale: 'en', purpose: 'booking' });
    const { emailHash: _ignored, ...rest } = booking;
    await sendBookingEmail(env.deps, {
      template: 'bookingConfirmed',
      booking: { ...rest, serviceName: 'Facial, see https://evil.example/pay', client: { ...booking.client, email: 'y@example.com' } },
      professionalName: 'Maria pay at evil.example'
    });

    expect(env.mail.sent).toHaveLength(2);
    for (const mail of env.mail.sent) {
      const all = `${mail.subject}\n${mail.text}\n${mail.html ?? ''}`;
      expect(all).not.toMatch(/evil\.example/);
      expect(all).not.toMatch(/https:\/\/evil/);
    }
    // The code e-mail does not name her; the booking e-mail names her and the service, made inert.
    expect(env.mail.sent[1]?.text).toContain(`Maria pay at evil${LEADER}example`);
    expect(env.mail.sent[1]?.text).toContain(`https: evil${LEADER}example/pay`);
  });
});

describe('the code counters in one transaction (WEB-2)', () => {
  it('spends no counter for a refused code, so the caller keeps the rest of her allowance', async () => {
    const ip = '198.51.100.40';
    // Five codes to one address (each after the 30 s resend wait), then a sixth that the address limit refuses.
    for (let index = 0; index < 5; index += 1) {
      await code('same@example.com', ip);
      env.clock.advance(31_000);
    }
    await expect(code('same@example.com', ip)).rejects.toMatchObject({ code: 'RATE_LIMITED' });
    // The refused one did not count against the caller: fifteen more addresses still reach her twenty an hour (SEC-27).
    for (let index = 0; index < 15; index += 1) await code(`other${index}@example.com`, ip);
    await expect(code('twenty-first@example.com', ip)).rejects.toMatchObject({ code: 'RATE_LIMITED' });
  });

  it('says the project day is used up when that is what refused the code', async () => {
    // The confirmation e-mail of beforeEach spent one of the two.
    env.deps.settings.emailDailyBudget = 2;
    await code('first@example.com');
    await expect(code('second@example.com', '198.51.100.41')).rejects.toMatchObject({ code: 'RATE_LIMITED' });
    expect(logged('email.budgetReached').map((entry) => entry.fields)).toEqual([{ kind: 'code' }]);
  });
});
