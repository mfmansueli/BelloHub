import { randomBytes, randomUUID } from 'node:crypto';

import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import { runCleanup } from '../../src/jobs/cleanup.js';
import { NO_OPTION_ID, YES_OPTION_ID } from '../../src/contracts/forms.js';
import { base64url } from '../../src/lib/crypto.js';
import type { FormLinkDoc, InboxItemDoc } from '../../src/lib/docs.js';
import { formLinkTokenHash } from '../../src/lib/formLinks.js';
import { refs, ts } from '../../src/lib/store.js';
import { acknowledgeMailboxItem } from '../../src/owner/acknowledgeMailboxItem.js';
import { cancelFormLink } from '../../src/owner/cancelFormLink.js';
import { createFormLink } from '../../src/owner/createFormLink.js';
import { deleteAccount } from '../../src/owner/deleteAccount.js';
import { ensureAccount } from '../../src/owner/ensureAccount.js';
import { getFormLinkOpens } from '../../src/owner/getFormLinkOpens.js';
import { getMailboxItem } from '../../src/owner/getMailboxItem.js';
import { getFormLinkContext } from '../../src/public/getFormLinkContext.js';
import { submitSealed } from '../../src/public/submitSealed.js';
import { handleInboxItemCreated } from '../../src/triggers/handleInboxItemCreated.js';
import { asBooked, book } from '../support/booking.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { captureWorld, ownerContext, publishProfileWithIntake, restoreWorld, seedProfessional } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// FORMS-B (docs/plans/forms-link-contract.md, D132): one individual link per client and form version. The server knows
// her uid, the token hash, the published questions and dates; never the client. One sealed answer per link.
const env = createTestEnv();
let pro: Professional;
let world: World;
const DAY = 86_400_000;

beforeAll(async () => {
  await resetEmulators(env, { storage: true });
  pro = await seedProfessional(env);
  world = await captureWorld(env, pro);
});

beforeEach(async () => {
  await resetEmulators(env, { storage: true });
  env.clock.set(Date.UTC(2026, 9, 1, 15, 0));
  env.push.calls.length = 0;
  env.logs.entries.length = 0;
  env.appStore.configured = true;
  await restoreWorld(env, world);
});

const owner = () => ownerContext(pro.uid);

function makeForm(overrides: Record<string, unknown> = {}) {
  return {
    formID: '6A1B2C3D-4E5F-4A6B-8C7D-8E9F0A1B2C3D',
    version: 1,
    title: 'Skin check',
    details: 'A few questions before your visit.',
    questions: [
      { id: 'A0000000-0000-4000-8000-000000000001', text: 'How does your skin feel?', kind: 'text', isRequired: true, options: [] },
      {
        id: 'A0000000-0000-4000-8000-000000000002',
        text: 'Any allergies?',
        kind: 'yesNo',
        isRequired: true,
        options: [{ id: YES_OPTION_ID, text: '' }, { id: NO_OPTION_ID, text: '' }]
      }
    ],
    ...overrides
  };
}

function envelope(kind: string, overrides: Record<string, unknown> = {}, ctBytes = 600) {
  return {
    v: 1,
    suite: 'hpke-x25519-hkdf-sha256-chacha20poly1305',
    keyId: pro.inboxKey.keyId,
    kind,
    itemId: randomUUID(),
    enc: base64url(randomBytes(32)),
    ct: base64url(randomBytes(ctBytes)),
    ...overrides
  };
}

interface Made {
  url: string;
  expiresAt: string;
}

async function giveActivePlan(): Promise<void> {
  await refs(env.deps.db).account(pro.uid).update({ plan: { state: 'active', expiresAt: ts(env.clock.now() + 30 * DAY), source: 'appStore' } });
}

async function make(linkId: string, form?: Record<string, unknown>, context = owner()): Promise<Made> {
  return (await env.call(createFormLink, { linkId, ...(form ? { form } : {}) }, context)) as Made;
}

function tokenOf(url: string): string {
  const match = /^https:\/\/bellohub\.test\/f\/([A-Za-z0-9_-]{22})$/.exec(url);
  if (!match?.[1]) throw new Error(`not a form link: ${url}`);
  return match[1];
}

const linkDoc = async (linkId: string) => (await refs(env.deps.db).formLink(linkId).get()).data() as FormLinkDoc | undefined;
const submit = (token: string, sealed: Record<string, unknown>, link?: 'form' | 'booking') =>
  env.call(submitSealed, { token, envelope: sealed, ...(link ? { link } : {}) }, { ip: '203.0.113.9' });
const context = (token: string) => env.call(getFormLinkContext, { token }) as Promise<Record<string, unknown> & { answered: boolean; content: Record<string, unknown> }>;

describe('createFormLink', () => {
  it('makes a link to one of her forms that stores only its hash, the questions and dates (nothing about the client)', async () => {
    await giveActivePlan();
    const linkId = randomUUID();

    const made = await make(linkId, makeForm());

    const token = tokenOf(made.url);
    expect(Date.parse(made.expiresAt)).toBe(env.clock.now() + 30 * DAY);
    const stored = await linkDoc(linkId);
    expect(stored).toMatchObject({ ownerUid: pro.uid, kind: 'custom', formVersion: 1, tokenHash: formLinkTokenHash(token) });
    expect(stored?.purgeAt.toMillis()).toBe(env.clock.now() + 37 * DAY);
    expect(Object.keys(stored ?? {}).sort()).toEqual(['createdAt', 'expiresAt', 'form', 'formVersion', 'kind', 'ownerUid', 'purgeAt', 'tokenHash']);
    expect(JSON.stringify(stored)).not.toContain(token);
  });

  it('is idempotent per link id: the same url and expiry, one document', async () => {
    await giveActivePlan();
    const linkId = randomUUID();
    const first = await make(linkId, makeForm());
    env.clock.advance(3 * DAY);

    const again = await make(linkId.toUpperCase(), makeForm());

    expect(again).toEqual(first);
    expect((await refs(env.deps.db).formLinks().get()).size).toBe(1);
  });

  it('refuses another form, the health form or another professional under an id that is taken (CONFLICT)', async () => {
    await giveActivePlan();
    await publishProfileWithIntake(env, pro);
    const linkId = randomUUID();
    await make(linkId, makeForm());

    await expect(make(linkId, makeForm({ title: 'Another title' }))).rejects.toMatchObject({ code: 'CONFLICT' });
    await expect(make(linkId)).rejects.toMatchObject({ code: 'CONFLICT' });
    await expect(make(linkId, makeForm(), ownerContext('someone-else'))).rejects.toMatchObject({ code: 'CONFLICT' });
    const health = randomUUID();
    await make(health);
    await expect(make(health, makeForm())).rejects.toMatchObject({ code: 'CONFLICT' });
  });

  it('needs an active plan for her own form (PRO_REQUIRED), never for the health form, and keeps a link made before', async () => {
    await publishProfileWithIntake(env, pro);
    await expect(make(randomUUID(), makeForm())).rejects.toMatchObject({ code: 'PRO_REQUIRED' });
    expect(tokenOf((await make(randomUUID())).url)).toHaveLength(22);

    await giveActivePlan();
    const linkId = randomUUID();
    const made = await make(linkId, makeForm());
    await refs(env.deps.db).account(pro.uid).update({ 'plan.state': 'expired' });
    expect(await make(linkId, makeForm())).toEqual(made);
    await expect(make(randomUUID(), makeForm())).rejects.toMatchObject({ code: 'PRO_REQUIRED' });
  });

  it('trusts the app\'s gate while the server cannot know her plan (D59: App Store verifier not configured)', async () => {
    env.appStore.configured = false;

    expect(tokenOf((await make(randomUUID(), makeForm())).url)).toHaveLength(22);
  });

  it('needs her published page (NOT_PUBLISHED) and, for the health form, her published health form (NOT_FOUND)', async () => {
    await env.call(ensureAccount, { countryCode: 'BR', locale: 'pt-BR' }, ownerContext('pro-new'));
    await expect(make(randomUUID(), undefined, ownerContext('pro-new'))).rejects.toMatchObject({ code: 'NOT_PUBLISHED' });
    await expect(make(randomUUID(), undefined, ownerContext('pro-nobody'))).rejects.toMatchObject({ code: 'NOT_PUBLISHED' });

    await expect(make(randomUUID())).rejects.toMatchObject({ code: 'NOT_FOUND' });
  });

  it('refuses a form carrying points, indicators or ranges, and needs a signed-in owner', async () => {
    await giveActivePlan();
    await expect(make(randomUUID(), makeForm({ indicators: [] }))).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    await expect(env.call(createFormLink, { linkId: randomUUID() })).rejects.toMatchObject({ code: 'UNAUTHENTICATED' });
  });

  it('logs ids only, never the token or the link', async () => {
    await giveActivePlan();
    const made = await make(randomUUID(), makeForm());

    const logged = JSON.stringify(env.logs.entries);
    expect(env.logs.entries.filter((entry) => entry.event === 'formLink.created')).toHaveLength(1);
    expect(logged).not.toContain(tokenOf(made.url));
    expect(logged).not.toContain('/f/');
    expect(logged).not.toContain('Skin check');
  });
});

describe('cancelFormLink', () => {
  it('deletes her link, so the page answers NOT_FOUND, and is safe to repeat', async () => {
    await giveActivePlan();
    const linkId = randomUUID();
    const token = tokenOf((await make(linkId, makeForm())).url);

    expect(await env.call(cancelFormLink, { linkId }, owner())).toEqual({ ok: true });

    expect(await linkDoc(linkId)).toBeUndefined();
    await expect(context(token)).rejects.toMatchObject({ code: 'NOT_FOUND' });
    await expect(submit(token, envelope('form'), 'form')).rejects.toMatchObject({ code: 'NOT_FOUND' });
    expect(await env.call(cancelFormLink, { linkId }, owner())).toEqual({ ok: true });
  });

  it('leaves another professional\'s link alone', async () => {
    await giveActivePlan();
    const linkId = randomUUID();
    await make(linkId, makeForm());

    expect(await env.call(cancelFormLink, { linkId }, ownerContext('someone-else'))).toEqual({ ok: true });

    expect(await linkDoc(linkId)).toBeDefined();
  });
});

describe('getFormLinkContext', () => {
  it('gives the page her form as published, her PUBLIC key and her name, and nothing about the client', async () => {
    await giveActivePlan();
    const linkId = randomUUID();
    const made = await make(linkId, makeForm());

    const opened = await context(tokenOf(made.url));

    expect(opened).toMatchObject({
      linkId,
      slug: pro.slug,
      professional: { displayName: 'Maria Souza', businessName: 'Maria Beauty', locales: ['pt-BR', 'en'] },
      expiresAt: made.expiresAt,
      answered: false,
      content: { kind: 'custom', form: makeForm() }
    });
    expect(opened.inboxKey).toEqual({ keyId: pro.inboxKey.keyId, alg: 'hpke-v1', pub: pro.inboxKey.pub });
  });

  it('serves her current health form for a health link', async () => {
    await publishProfileWithIntake(env, pro);
    const opened = await context(tokenOf((await make(randomUUID())).url));

    expect(opened.content).toEqual({ kind: 'health', formVersion: 2, template: { questions: [{ key: 'allergies', required: true }] } });
  });

  it('says LINK_EXPIRED after thirty days, NOT_FOUND once purged, and refuses unknown tokens', async () => {
    await giveActivePlan();
    const token = tokenOf((await make(randomUUID(), makeForm())).url);
    env.clock.advance(30 * DAY - 1);
    expect((await context(token)).answered).toBe(false);

    env.clock.advance(1);
    await expect(context(token)).rejects.toMatchObject({ code: 'LINK_EXPIRED', details: { slug: pro.slug } });
    await expect(submit(token, envelope('form'), 'form')).rejects.toMatchObject({ code: 'LINK_EXPIRED' });
    env.clock.advance(7 * DAY);
    await expect(context(token)).rejects.toMatchObject({ code: 'NOT_FOUND' });
    await expect(context('z'.repeat(22))).rejects.toMatchObject({ code: 'NOT_FOUND' });
  });
});

describe('the opening of a form link (P6, D230)', () => {
  const opens = (linkIds: string[], context = owner()) =>
    env.call(getFormLinkOpens, { linkIds }, context) as Promise<{ links: { linkId: string; openedAt: string }[] }>;

  it('records the first opening as a time only, and keeps it when the page opens again', async () => {
    await giveActivePlan();
    const linkId = randomUUID();
    const token = tokenOf((await make(linkId, makeForm())).url);
    expect((await linkDoc(linkId))?.openedAt).toBeUndefined();

    await context(token);
    const first = env.clock.now();
    env.clock.advance(3_600_000);
    await context(token);

    expect((await linkDoc(linkId))?.openedAt?.toMillis()).toBe(first);
    expect(await opens([linkId])).toEqual({ links: [{ linkId, openedAt: new Date(first).toISOString() }] });
  });

  it('answers only her own opened links: another professional, an unopened or unknown link is simply missing', async () => {
    await giveActivePlan();
    const opened = randomUUID();
    const unopened = randomUUID();
    await context(tokenOf((await make(opened, makeForm())).url));
    await make(unopened, makeForm());

    expect((await opens([opened, unopened, randomUUID()])).links.map((link) => link.linkId)).toEqual([opened]);
    await expect(opens([opened], ownerContext('someone-else'))).resolves.toEqual({ links: [] });
  });

  it('records nothing once the link is answered, and a cancelled link is gone from the answer', async () => {
    await giveActivePlan();
    const linkId = randomUUID();
    const token = tokenOf((await make(linkId, makeForm())).url);
    await submit(token, envelope('form'), 'form');

    await context(token);
    expect((await linkDoc(linkId))?.openedAt).toBeUndefined();

    const other = randomUUID();
    await context(tokenOf((await make(other, makeForm())).url));
    await env.call(cancelFormLink, { linkId: other }, owner());
    await expect(opens([other])).resolves.toEqual({ links: [] });
  });
});

describe('submitSealed through a form link', () => {
  async function customLink(): Promise<{ linkId: string; token: string }> {
    await giveActivePlan();
    const linkId = randomUUID();
    return { linkId, token: tokenOf((await make(linkId, makeForm())).url) };
  }

  it('stores her own form\'s answer as kind "form" with the link id and no booking, and marks the link answered', async () => {
    const { linkId, token } = await customLink();
    const sealed = envelope('form');

    expect(await submit(token, sealed, 'form')).toEqual({ ok: true });

    const item = (await refs(env.deps.db).inboxItem(pro.uid, sealed.itemId).get()).data() as InboxItemDoc;
    expect(item).toMatchObject({ ownerUid: pro.uid, formLinkId: linkId, kind: 'form', sizeBytes: 600 });
    expect(item.bookingId).toBeUndefined();
    expect(Object.keys(item).sort()).toEqual(['createdAt', 'ctHash', 'envelope', 'expiresAt', 'formLinkId', 'keyId', 'kind', 'ownerUid', 'sizeBytes']);
    expect((await linkDoc(linkId))?.answeredAt?.toMillis()).toBe(env.clock.now());
    expect((await context(token)).answered).toBe(true);
    expect(await env.call(getMailboxItem, { itemId: sealed.itemId }, owner())).toMatchObject({ kind: 'form', formLinkId: linkId });
  });

  it('stores a health form through a health link as "intake", with no booking and no contact written', async () => {
    await publishProfileWithIntake(env, pro);
    const linkId = randomUUID();
    const token = tokenOf((await make(linkId)).url);
    const sealed = envelope('intake');

    expect(await submit(token, sealed, 'form')).toEqual({ ok: true });

    const item = (await refs(env.deps.db).inboxItem(pro.uid, sealed.itemId).get()).data() as InboxItemDoc;
    expect(item).toMatchObject({ formLinkId: linkId, kind: 'intake' });
    expect(item.bookingId).toBeUndefined();
    expect((await refs(env.deps.db).contacts().get()).size).toBe(0);
    expect((await refs(env.deps.db).bookings().get()).size).toBe(0);
  });

  it('refuses a kind the link is not for (KIND_MISMATCH), also "form" on a booking link', async () => {
    const { token } = await customLink();
    await publishProfileWithIntake(env, pro);
    const healthToken = tokenOf((await make(randomUUID())).url);
    const booked = asBooked(await book(env, pro));

    await expect(submit(token, envelope('intake'), 'form')).rejects.toMatchObject({ code: 'KIND_MISMATCH' });
    await expect(submit(token, envelope('checkin'), 'form')).rejects.toMatchObject({ code: 'KIND_MISMATCH' });
    // D177: a client's photo goes only through her booking's link.
    await expect(submit(token, envelope('avatar'), 'form')).rejects.toMatchObject({ code: 'KIND_MISMATCH' });
    await expect(submit(healthToken, envelope('avatar'), 'form')).rejects.toMatchObject({ code: 'KIND_MISMATCH' });
    await expect(submit(healthToken, envelope('form'), 'form')).rejects.toMatchObject({ code: 'KIND_MISMATCH' });
    await expect(submit(booked.manageToken, envelope('form'))).rejects.toMatchObject({ code: 'KIND_MISMATCH' });
    expect((await refs(env.deps.db).inboxItems(pro.uid).get()).size).toBe(0);
  });

  it('takes one answer: the same envelope again is a success, also after the app collected it; another is ALREADY_ANSWERED', async () => {
    const { token } = await customLink();
    const sealed = envelope('form');
    await submit(token, sealed, 'form');

    expect(await submit(token, sealed, 'form')).toEqual({ ok: true });
    await expect(submit(token, envelope('form'), 'form')).rejects.toMatchObject({ code: 'ALREADY_ANSWERED' });
    await env.call(acknowledgeMailboxItem, { itemId: sealed.itemId }, owner());
    expect(await submit(token, sealed, 'form')).toEqual({ ok: true });
    expect((await refs(env.deps.db).inboxItems(pro.uid).get()).size).toBe(0);
    await expect(submit(token, envelope('form'), 'form')).rejects.toMatchObject({ code: 'ALREADY_ANSWERED' });
  });

  it('keeps one answer when two different envelopes race', async () => {
    const { token } = await customLink();

    const results = await Promise.allSettled([submit(token, envelope('form'), 'form'), submit(token, envelope('form'), 'form')]);

    expect(results.filter((result) => result.status === 'fulfilled')).toHaveLength(1);
    expect((await refs(env.deps.db).inboxItems(pro.uid).get()).size).toBe(1);
  });

  it('reads a form-link token only with link "form", and caps an answer at 192 KiB', async () => {
    const { token } = await customLink();

    await expect(submit(token, envelope('form'))).rejects.toMatchObject({ code: 'NOT_FOUND' });
    await expect(submit(token, envelope('form', {}, 194 * 1024), 'form')).rejects.toMatchObject({ code: 'PAYLOAD_TOO_LARGE' });
    expect(await submit(token, envelope('form', {}, 188 * 1024), 'form')).toEqual({ ok: true });
  });

  it('wakes her app with the generic mailbox alert, the item id only', async () => {
    await refs(env.deps.db).devices(pro.uid).doc('phone-1').set({ fcmToken: 'f'.repeat(40), platform: 'ios', lastSeenAt: new Date() });
    const { token } = await customLink();
    const sealed = envelope('form');
    await submit(token, sealed, 'form');

    await handleInboxItemCreated(env.deps, pro.uid, sealed.itemId, 'form');

    expect(env.push.messages()).toEqual([{ kind: 'mailbox', id: sealed.itemId }]);
  });
});

describe('the sealed prefill and the time of the answer (P9, D253, D254)', () => {
  const prefill = () => ({ v: 1, iv: base64url(randomBytes(12)), ct: base64url(randomBytes(1024 + 16)) });
  const makeHealth = async (linkId: string, sealed: Record<string, unknown>) =>
    (await env.call(createFormLink, { linkId, prefill: sealed }, owner())) as Made;

  it('stores a health link\'s prefill opaque and serves it while the link has no answer', async () => {
    await publishProfileWithIntake(env, pro);
    const linkId = randomUUID();
    const sealed = prefill();

    const made = await makeHealth(linkId, sealed);

    expect((await linkDoc(linkId))?.prefill).toEqual(sealed);
    const opened = await context(tokenOf(made.url));
    expect(opened.prefill).toEqual(sealed);
    expect(opened.answeredAt).toBeUndefined();
    // The page's address never carries the key: the server makes the address, the app adds the fragment.
    expect(made.url).not.toContain('#');
  });

  it('keeps the first prefill when the same link is asked again (a retry seals with another nonce)', async () => {
    await publishProfileWithIntake(env, pro);
    const linkId = randomUUID();
    const first = prefill();
    const made = await makeHealth(linkId, first);

    expect(await makeHealth(linkId, prefill())).toEqual(made);
    expect((await linkDoc(linkId))?.prefill).toEqual(first);
  });

  it('refuses a prefill on her own form or a consent, and a malformed or oversized one', async () => {
    await giveActivePlan();
    await publishProfileWithIntake(env, pro);
    await expect(env.call(createFormLink, { linkId: randomUUID(), form: makeForm(), prefill: prefill() }, owner())).rejects.toMatchObject({
      code: 'INVALID_ARGUMENT'
    });
    await expect(makeHealth(randomUUID(), { v: 1, iv: 'short', ct: base64url(randomBytes(64)) })).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    await expect(makeHealth(randomUUID(), { v: 2, iv: base64url(randomBytes(12)), ct: base64url(randomBytes(64)) })).rejects.toMatchObject({
      code: 'INVALID_ARGUMENT'
    });
    await expect(makeHealth(randomUUID(), { v: 1, iv: base64url(randomBytes(12)), ct: base64url(randomBytes(32 * 1024 + 17)) })).rejects.toMatchObject({
      code: 'INVALID_ARGUMENT'
    });
    expect(await makeHealth(randomUUID(), { v: 1, iv: base64url(randomBytes(12)), ct: base64url(randomBytes(32 * 1024 + 16)) })).toMatchObject({
      url: expect.any(String)
    });
  });

  it('deletes the prefill with the answer and says when the answer arrived (a time only)', async () => {
    await publishProfileWithIntake(env, pro);
    const linkId = randomUUID();
    const token = tokenOf((await makeHealth(linkId, prefill())).url);
    env.clock.advance(60_000);
    const answeredAt = env.clock.now();

    await submit(token, envelope('intake'), 'form');

    expect((await linkDoc(linkId))?.prefill).toBeUndefined();
    const opened = await context(token);
    expect(opened).toMatchObject({ answered: true, answeredAt: new Date(answeredAt).toISOString() });
    expect(opened.prefill).toBeUndefined();
  });

  it('never logs the prefill', async () => {
    await publishProfileWithIntake(env, pro);
    const sealed = prefill();
    const token = tokenOf((await makeHealth(randomUUID(), sealed)).url);
    await context(token);

    expect(JSON.stringify(env.logs.entries)).not.toContain(sealed.ct);
    expect(JSON.stringify(env.logs.entries)).not.toContain(sealed.iv);
  });
});

describe('retention', () => {
  it('purges a link seven days after it expired, not before', async () => {
    await giveActivePlan();
    const linkId = randomUUID();
    await make(linkId, makeForm());
    const made = env.clock.now();

    expect((await runCleanup(env.deps, made + 37 * DAY - 1)).formLinks).toBe(0);
    expect(await linkDoc(linkId)).toBeDefined();
    expect((await runCleanup(env.deps, made + 37 * DAY)).formLinks).toBe(1);
    expect(await linkDoc(linkId)).toBeUndefined();
  });

  it('removes her links with her account and leaves another professional\'s', async () => {
    env.appStore.configured = false;
    const mine = randomUUID();
    await make(mine, makeForm());
    const other = await seedProfessional(env, { uid: 'pro-other', slug: 'other-pro' });
    const theirs = randomUUID();
    await make(theirs, makeForm(), ownerContext(other.uid));

    await env.call(deleteAccount, { confirm: true }, owner());

    expect(await linkDoc(mine)).toBeUndefined();
    expect(await linkDoc(theirs)).toBeDefined();
  });
});
