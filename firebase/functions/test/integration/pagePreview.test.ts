import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import { runCleanup } from '../../src/jobs/cleanup.js';
import type { PagePreviewDoc } from '../../src/lib/docs.js';
import { previewTokenHash } from '../../src/lib/pagePreview.js';
import { refs } from '../../src/lib/store.js';
import { createPagePreview } from '../../src/owner/createPagePreview.js';
import { ensureAccount } from '../../src/owner/ensureAccount.js';
import { getPreviewPage } from '../../src/public/getPreviewPage.js';
import { getPreviewSlots } from '../../src/public/getPreviewSlots.js';
import { getPublicPage } from '../../src/public/getPublicPage.js';
import { asBooked, book } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { captureWorld, FRIDAY_10, mariaAvailability, mariaProfile, ownerContext, restoreWorld, SERVICE, seedProfessional } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// D280 (BB11, BB12): "See the whole page". Her draft opens on the web behind a 30-minute token, exactly as it would be
// published, never bookable; nothing of it reaches her real page.
const env = createTestEnv();
let pro: Professional;
let world: World;
const MINUTE = 60_000;

interface PreviewOut {
  token: string;
  url: string;
  expiresAt: string;
}

interface PageOut {
  profile: { displayName: string; slug: string; services: { id: string }[]; booking: { acceptingBookings: boolean } };
  intakeAvailable: boolean;
  preview: true;
  expiresAt: string;
}

interface SlotsOut {
  paused: boolean;
  days: { date: string; slots: string[]; more?: string[] }[];
}

beforeAll(async () => {
  await resetEmulators(env);
  pro = await seedProfessional(env);
  world = await captureWorld(env, pro);
});

beforeEach(async () => {
  await resetEmulators(env);
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  await restoreWorld(env, world);
});

const owner = () => ownerContext(pro.uid);

const draft = (profile: Parameters<typeof mariaProfile>[1] = {}, availability: Parameters<typeof mariaAvailability>[0] = {}) => ({
  profile: mariaProfile(pro.inboxKey, { displayName: 'Maria Draft', ...profile }),
  availability: mariaAvailability(availability)
});

const preview = async (input: Record<string, unknown> = draft()): Promise<PreviewOut> =>
  (await env.call(createPagePreview, input, owner())) as PreviewOut;

const slotsOf = async (token: string, input: Record<string, unknown> = {}): Promise<SlotsOut> =>
  (await env.call(getPreviewSlots, { token, serviceId: SERVICE.glowFacial, from: '2026-10-02', to: '2026-10-02', ...input })) as SlotsOut;

const freeOf = (response: SlotsOut): string[] => [...(response.days[0]?.slots ?? []), ...(response.days[0]?.more ?? [])];

describe('createPagePreview and getPreviewPage', () => {
  it('opens her draft for 30 minutes behind /v/<token> and leaves her real page untouched', async () => {
    const made = await preview();
    expect(made.url).toBe(`https://bellohub.test/v/${made.token}`);
    expect(Date.parse(made.expiresAt)).toBe(env.clock.now() + 30 * MINUTE);

    const page = (await env.call(getPreviewPage, { token: made.token })) as PageOut;
    expect(page.preview).toBe(true);
    expect(page.profile.displayName).toBe('Maria Draft');
    expect(page.profile.slug).toBe(pro.slug);
    expect(page.expiresAt).toBe(made.expiresAt);
    expect(JSON.stringify(page)).not.toContain(pro.uid);

    const live = (await env.call(getPublicPage, { slug: pro.slug })) as PageOut;
    expect(live.profile.displayName).toBe('Maria Souza');
  });

  it('keeps only the token hash, and not the health form template', async () => {
    const intake = { formVersion: 1, template: { questions: [{ id: 'q1', text: 'Any allergies?' }] } };
    const made = await preview(draft({ intake }));
    const stored = (await refs(env.deps.db).pagePreview(pro.uid).get()).data() as PagePreviewDoc;
    expect(stored.tokenHash).toBe(previewTokenHash(made.token));
    expect(JSON.stringify(stored)).not.toContain(made.token);
    expect(JSON.stringify(stored)).not.toContain('Any allergies?');
    const page = (await env.call(getPreviewPage, { token: made.token })) as PageOut;
    expect(page.intakeAvailable).toBe(true);
  });

  it('stops the previous token when she opens a new preview', async () => {
    const first = await preview();
    const second = await preview();
    await expect(env.call(getPreviewPage, { token: first.token })).rejects.toMatchObject({ code: 'NOT_FOUND' });
    await expect(env.call(getPreviewPage, { token: second.token })).resolves.toMatchObject({ preview: true });
  });

  it('ends after 30 minutes, and the cleanup job removes it', async () => {
    const made = await preview();
    env.clock.set(env.clock.now() + 30 * MINUTE);
    await expect(env.call(getPreviewPage, { token: made.token })).rejects.toMatchObject({ code: 'NOT_FOUND' });
    await expect(slotsOf(made.token)).rejects.toMatchObject({ code: 'NOT_FOUND' });
    const report = await runCleanup(env.deps, env.clock.now());
    expect(report.previews).toBe(1);
    expect((await refs(env.deps.db).pagePreview(pro.uid).get()).exists).toBe(false);
  });

  it('answers NOT_FOUND for a token nobody made', async () => {
    await expect(env.call(getPreviewPage, { token: 'A'.repeat(22) })).rejects.toMatchObject({ code: 'NOT_FOUND' });
  });

  it('needs her link, like publishProfile, and checks the draft like it', async () => {
    const who = ownerContext('pro-no-slug');
    await env.call(ensureAccount, { countryCode: 'BR', locale: 'pt-BR' }, who);
    await expect(env.call(createPagePreview, draft(), who)).rejects.toMatchObject({ code: 'NOT_FOUND' });
    const services = mariaProfile(pro.inboxKey).services;
    await expect(preview(draft({ services: [services[0]!, services[0]!] }))).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
  });
});

describe('getPreviewSlots', () => {
  it('offers the times of her draft hours, with her real bookings still taken', async () => {
    asBooked(await book(env, pro));
    const made = await preview(draft({}, { weekly: [6].map((weekday) => ({ weekday, startMinutes: 9 * 60, endMinutes: 15 * 60 })) }));
    const free = freeOf(await slotsOf(made.token));
    expect(free.length).toBeGreaterThan(0);
    // Her draft closes at 15:00 (18:00 UTC; the published page is open until 19:00), and the visit booked at 10:00
    // (13:00 UTC) is still hers.
    expect(free.every((start) => Date.parse(start) < Date.parse('2026-10-02T18:00:00.000Z'))).toBe(true);
    expect(free).not.toContain(FRIDAY_10);
  });

  it('answers paused, with no times, for a draft that takes no bookings', async () => {
    const base = mariaProfile(pro.inboxKey);
    const made = await preview(draft({ booking: { ...base.booking, acceptingBookings: false } }));
    const slots = await slotsOf(made.token);
    expect(slots.paused).toBe(true);
    expect(freeOf(slots)).toEqual([]);
  });

  it('answers no times for a draft without hours', async () => {
    const made = await preview({ profile: draft().profile });
    expect(freeOf(await slotsOf(made.token))).toEqual([]);
  });
});
