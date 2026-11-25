import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import { runCleanup } from '../../src/jobs/cleanup.js';
import { respondBookingRequest } from '../../src/owner/respondBookingRequest.js';
import { refs } from '../../src/lib/store.js';
import { asBooked, book, bookingDoc } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { captureWorld, ownerContext, restoreWorld, seedProfessional } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// CROSS-SYSTEM-12: a verified booking request she never answers is released 48 hours after it was made (or at the
// visit's start), and the client is told by e-mail with her page to choose another time.
const env = createTestEnv();
let pro: Professional;
let world: World;
const HOUR = 3_600_000;
const NOW = Date.UTC(2026, 9, 1, 15, 0);
const ANA = { name: 'Ana Costa', phone: '+5511987654321', email: 'ana@example.com' };
const NEXT_WEEK = '2026-10-08T13:00:00.000Z';

beforeAll(async () => {
  await resetEmulators(env);
  pro = await seedProfessional(env);
  world = await captureWorld(env, pro);
});

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(NOW);
  await restoreWorld(env, world);
  await refs(env.deps.db).profile(pro.slug).update({ 'booking.requiresApproval': true });
  env.mail.sent.length = 0;
});

describe('a verified request nobody answers (CROSS-SYSTEM-12)', () => {
  it('is released after 48 hours: declined, its time free, and the client e-mailed once with her page', async () => {
    const outcome = asBooked(await book(env, pro, { client: ANA, startsAt: NEXT_WEEK }));
    expect(outcome.status).toBe('pendingApproval');
    expect(outcome.requestExpiresAt).toBe(new Date(NOW + 48 * HOUR).toISOString());
    env.mail.sent.length = 0;

    expect((await runCleanup(env.deps, NOW + 48 * HOUR - 1)).expiredRequests).toBe(0);
    expect((await runCleanup(env.deps, NOW + 48 * HOUR)).expiredRequests).toBe(1);
    expect((await runCleanup(env.deps, NOW + 49 * HOUR)).expiredRequests).toBe(0);

    const stored = await bookingDoc(env, outcome.bookingId);
    expect(stored.status).toBe('declined');
    expect(stored.expiredAt).toBeDefined();
    expect(env.mail.sent).toHaveLength(1);
    expect(env.mail.sent[0]?.to).toBe(ANA.email);
    expect(env.mail.sent[0]?.text).toContain(`https://bellohub.test/${pro.slug}`);
  });

  it('is released at the visit start when that comes first', async () => {
    const soon = new Date(NOW + 30 * HOUR).toISOString();
    const outcome = asBooked(await book(env, pro, { client: ANA, startsAt: soon }));
    expect(outcome.requestExpiresAt).toBe(soon);
  });

  it('is never released once she answered it', async () => {
    const outcome = asBooked(await book(env, pro, { client: ANA, startsAt: NEXT_WEEK }));
    await env.call(respondBookingRequest, { bookingId: outcome.bookingId, decision: 'approve' }, ownerContext(pro.uid));
    env.mail.sent.length = 0;

    expect((await runCleanup(env.deps, NOW + 48 * HOUR)).expiredRequests).toBe(0);
    expect((await bookingDoc(env, outcome.bookingId)).status).toBe('confirmed');
    expect(env.mail.sent).toHaveLength(0);
  });
});
