import { randomBytes, randomUUID } from 'node:crypto';

import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import { consentTextHash } from '../../src/contracts/forms.js';
import { base64url } from '../../src/lib/crypto.js';
import type { FormLinkDoc, InboxItemDoc } from '../../src/lib/docs.js';
import { refs, ts } from '../../src/lib/store.js';
import { acknowledgeMailboxItem } from '../../src/owner/acknowledgeMailboxItem.js';
import { createFormLink } from '../../src/owner/createFormLink.js';
import { deleteClientServerData } from '../../src/owner/deleteClientServerData.js';
import { getMailboxItem } from '../../src/owner/getMailboxItem.js';
import { getFormLinkContext } from '../../src/public/getFormLinkContext.js';
import { submitSealed } from '../../src/public/submitSealed.js';
import { handleInboxItemCreated } from '../../src/triggers/handleInboxItemCreated.js';
import { createTestEnv, envelopeBlobs, resetEmulators } from '../support/env.js';
import { captureWorld, ownerContext, publishProfileWithIntake, restoreWorld, seedProfessional } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// D188 (F1): photo and file requests (one sealed envelope per item, large ones in Storage), consents signed by link
// (D191), the link limits (SEC-09), the 30-day life and the deletion of a client's links, against the emulators.
const env = createTestEnv();
let pro: Professional;
let world: World;
const DAY = 86_400_000;
const KIB = 1024;

beforeAll(async () => {
  await resetEmulators(env, { storage: true });
  pro = await seedProfessional(env);
  world = await captureWorld(env, pro);
});

beforeEach(async () => {
  await resetEmulators(env, { storage: true });
  env.clock.set(Date.UTC(2026, 11, 6, 15, 0));
  env.push.calls.length = 0;
  env.logs.entries.length = 0;
  env.appStore.configured = true;
  await restoreWorld(env, world);
  await refs(env.deps.db).account(pro.uid).update({ plan: { state: 'active', expiresAt: ts(env.clock.now() + 30 * DAY), source: 'appStore' } });
});

const owner = () => ownerContext(pro.uid);

function requestForm() {
  return {
    formID: '6A1B2C3D-4E5F-4A6B-8C7D-8E9F0A1B2C3D',
    version: 1,
    title: 'Before your procedure',
    details: '',
    questions: [
      { id: 'A0000000-0000-4000-8000-000000000001', text: 'What would you like?', kind: 'text', isRequired: true, options: [] },
      {
        id: 'A0000000-0000-4000-8000-000000000002',
        text: 'Your face today',
        kind: 'photo',
        isRequired: true,
        options: [],
        photo: { purpose: 'before', count: 2, showsTips: true, details: 'From the front and from each side, in daylight' }
      },
      { id: 'A0000000-0000-4000-8000-000000000003', text: 'Recent exams', kind: 'file', isRequired: false, options: [], file: { count: 1 } }
    ]
  };
}

const CONSENT_TEXT = 'Eu autorizo o procedimento.\nFui informada dos riscos.';
function consent(text = CONSENT_TEXT) {
  return { consentID: '7B1B2C3D-4E5F-4A6B-8C7D-8E9F0A1B2C3D', version: 1, title: 'Termo de consentimento', text, textHash: consentTextHash(text), asksSelfie: true };
}

function envelope(kind: string, ctBytes = 600) {
  return {
    v: 1,
    suite: 'hpke-x25519-hkdf-sha256-chacha20poly1305',
    keyId: pro.inboxKey.keyId,
    kind,
    itemId: randomUUID(),
    enc: base64url(randomBytes(32)),
    ct: base64url(randomBytes(ctBytes))
  };
}

function tokenOf(url: string): string {
  const match = /\/f\/([A-Za-z0-9_-]{22})$/.exec(url);
  if (!match?.[1]) throw new Error(`not a form link: ${url}`);
  return match[1];
}

async function make(input: Record<string, unknown>, context = owner()): Promise<{ linkId: string; token: string }> {
  const linkId = randomUUID();
  const made = (await env.call(createFormLink, { linkId, ...input }, context)) as { url: string };
  return { linkId, token: tokenOf(made.url) };
}

const linkDoc = async (linkId: string) => (await refs(env.deps.db).formLink(linkId).get()).data() as FormLinkDoc | undefined;
const item = async (itemId: string) => (await refs(env.deps.db).inboxItem(pro.uid, itemId).get()).data() as InboxItemDoc | undefined;
const submit = (token: string, sealed: Record<string, unknown>) => env.call(submitSealed, { token, envelope: sealed, link: 'form' }, { ip: '203.0.113.9' });
const context = (token: string) => env.call(getFormLinkContext, { token }) as Promise<Record<string, unknown>>;

describe('a form with photo and file requests', () => {
  it('keeps the requests on the link as its slots and serves them to the page', async () => {
    const { linkId, token } = await make({ form: requestForm() });

    expect(await linkDoc(linkId)).toMatchObject({ kind: 'custom', photoSlots: 2, fileSlots: 1 });
    expect((await context(token)).content).toEqual({ kind: 'custom', form: requestForm() });
  });

  it('takes each photo and file in its own envelope, a large one in Storage, for 30 days, waking the app only', async () => {
    await refs(env.deps.db).devices(pro.uid).doc('phone-1').set({ fcmToken: 'f'.repeat(40), platform: 'ios', lastSeenAt: new Date() });
    const { linkId, token } = await make({ form: requestForm() });
    const photo = envelope('formPhoto', 300 * KIB);
    const file = envelope('formFile', 900);

    expect(await submit(token, photo)).toEqual({ ok: true });
    expect(await submit(token, file)).toEqual({ ok: true });

    const stored = await item(photo.itemId);
    expect(stored).toMatchObject({ kind: 'formPhoto', formLinkId: linkId, sizeBytes: 300 * KIB });
    expect(stored?.envelope).toBeUndefined();
    expect(await envelopeBlobs(env, pro.uid, photo.itemId)).toHaveLength(1);
    expect(stored?.expiresAt.toMillis()).toBe(env.clock.now() + 30 * DAY);
    expect((await item(file.itemId))?.envelope).toBeDefined();
    expect(await env.call(getMailboxItem, { itemId: photo.itemId }, owner())).toMatchObject({ kind: 'formPhoto', formLinkId: linkId });
    const link = await linkDoc(linkId);
    expect(Object.keys(link?.items ?? {}).sort()).toEqual([photo.itemId, file.itemId].sort());
    expect(link?.answeredAt).toBeUndefined();

    await handleInboxItemCreated(env.deps, pro.uid, photo.itemId, 'formPhoto');
    expect(env.push.calls.at(-1)?.message).toMatchObject({ kind: 'mailbox', silent: true });
  });

  it('accepts only as many of each kind as the form asks for (SEC-09), and a retry of one as a success', async () => {
    const { token } = await make({ form: requestForm() });
    const first = envelope('formPhoto');
    await submit(token, first);
    await submit(token, envelope('formPhoto'));

    await expect(submit(token, envelope('formPhoto'))).rejects.toMatchObject({ code: 'RATE_LIMITED' });
    expect(await submit(token, first)).toEqual({ ok: true });
    await env.call(acknowledgeMailboxItem, { itemId: first.itemId }, owner());
    expect(await submit(token, first)).toEqual({ ok: true });
    await submit(token, envelope('formFile'));
    await expect(submit(token, envelope('formFile'))).rejects.toMatchObject({ code: 'RATE_LIMITED' });
  });

  it('keeps one slot when two photos race for it', async () => {
    const { linkId, token } = await make({ form: requestForm() });
    await submit(token, envelope('formPhoto'));

    const results = await Promise.allSettled([submit(token, envelope('formPhoto')), submit(token, envelope('formPhoto'))]);

    expect(results.filter((result) => result.status === 'fulfilled')).toHaveLength(1);
    expect(Object.keys((await linkDoc(linkId))?.items ?? {})).toHaveLength(2);
  });

  it('takes no new item once the answer is in, and none of a kind the form does not ask for', async () => {
    const { token } = await make({ form: requestForm() });
    await submit(token, envelope('form'));

    await expect(submit(token, envelope('formPhoto'))).rejects.toMatchObject({ code: 'ALREADY_ANSWERED' });

    const plain = await make({ form: { ...requestForm(), questions: requestForm().questions.slice(0, 1) } });
    await expect(submit(plain.token, envelope('formPhoto'))).rejects.toMatchObject({ code: 'KIND_MISMATCH' });
    await publishProfileWithIntake(env, pro);
    const health = await make({});
    await expect(submit(health.token, envelope('formFile'))).rejects.toMatchObject({ code: 'KIND_MISMATCH' });
  });

  it('caps a photo envelope at its size and refuses items after the link expired', async () => {
    const { token } = await make({ form: requestForm() });
    await expect(submit(token, envelope('formPhoto', 4 * 1024 * KIB + 100 * KIB))).rejects.toMatchObject({ code: 'PAYLOAD_TOO_LARGE' });

    env.clock.advance(30 * DAY);
    await expect(submit(token, envelope('formPhoto'))).rejects.toMatchObject({ code: 'LINK_EXPIRED' });
  });
});

describe('a consent signed by link (D188, D191)', () => {
  it('serves her words, their hash and the visit time, and nothing about the client', async () => {
    const visit = { startsAt: '2026-12-10T13:00:00.000Z', timeZone: 'America/Sao_Paulo' };
    const { linkId, token } = await make({ consent: consent(), visit });

    const stored = await linkDoc(linkId);
    expect(stored).toMatchObject({ kind: 'consent', formVersion: 1, consent: consent() });
    expect(Object.keys(stored ?? {}).sort()).toEqual(['consent', 'createdAt', 'expiresAt', 'formVersion', 'kind', 'ownerUid', 'purgeAt', 'tokenHash', 'visit']);
    expect(await context(token)).toMatchObject({ answered: false, visit, content: { kind: 'consent', consent: consent() } });
  });

  it('is Pro like her forms, idempotent with the same words and CONFLICT with others', async () => {
    const linkId = randomUUID();
    const first = await env.call(createFormLink, { linkId, consent: consent() }, owner());
    expect(await env.call(createFormLink, { linkId, consent: consent() }, owner())).toEqual(first);
    await expect(env.call(createFormLink, { linkId, consent: consent('Other words') }, owner())).rejects.toMatchObject({ code: 'CONFLICT' });
    await expect(env.call(createFormLink, { linkId: randomUUID(), consent: { ...consent(), textHash: consentTextHash('x') } }, owner()))
      .rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });

    await refs(env.deps.db).account(pro.uid).update({ 'plan.state': 'expired' });
    await expect(make({ consent: consent() })).rejects.toMatchObject({ code: 'PRO_REQUIRED' });
  });

  it('takes one signature with its selfie (in Storage when large) and rings with the generic "signed" alert', async () => {
    await refs(env.deps.db).devices(pro.uid).doc('phone-1').set({ fcmToken: 'f'.repeat(40), platform: 'ios', lastSeenAt: new Date() });
    const { linkId, token } = await make({ consent: consent() });
    const signed = envelope('consentSignature', 450 * KIB);

    await expect(submit(token, envelope('form'))).rejects.toMatchObject({ code: 'KIND_MISMATCH' });
    expect(await submit(token, signed)).toEqual({ ok: true });
    await expect(submit(token, envelope('consentSignature'))).rejects.toMatchObject({ code: 'ALREADY_ANSWERED' });
    await expect(submit(token, envelope('consentSignature', 700 * KIB))).rejects.toMatchObject({ code: 'PAYLOAD_TOO_LARGE' });

    expect(await item(signed.itemId)).toMatchObject({ kind: 'consentSignature', formLinkId: linkId });
    expect(await envelopeBlobs(env, pro.uid, signed.itemId)).toHaveLength(1);
    expect((await linkDoc(linkId))?.answeredAt).toBeDefined();
    await handleInboxItemCreated(env.deps, pro.uid, signed.itemId, 'consentSignature');
    expect(env.push.messages().at(-1)).toEqual({ kind: 'mailbox', id: signed.itemId, mailboxEvent: 'signed' });
  });
});

describe('deleting a client', () => {
  it('removes the links her app names, their items and their Storage objects, and leaves the rest', async () => {
    const mine = await make({ form: requestForm() });
    const photo = envelope('formPhoto', 300 * KIB);
    await submit(mine.token, photo);
    await submit(mine.token, envelope('form'));
    const signed = await make({ consent: consent() });
    await submit(signed.token, envelope('consentSignature'));
    const kept = await make({ form: requestForm() });
    const other = await seedProfessional(env, { uid: 'pro-other', slug: 'other-pro' });
    env.appStore.configured = false;
    const theirs = await make({ form: requestForm() }, ownerContext(other.uid));

    const result = (await env.call(
      deleteClientServerData,
      { formLinkIds: [mine.linkId, signed.linkId, theirs.linkId] },
      owner()
    )) as { deleted: { formLinks: number; mailboxItems: number } };

    expect(result.deleted).toMatchObject({ formLinks: 2, mailboxItems: 3 });
    expect(await linkDoc(mine.linkId)).toBeUndefined();
    expect(await linkDoc(signed.linkId)).toBeUndefined();
    expect(await linkDoc(kept.linkId)).toBeDefined();
    expect(await linkDoc(theirs.linkId)).toBeDefined();
    expect(await envelopeBlobs(env, pro.uid, photo.itemId)).toEqual([]);
    expect((await refs(env.deps.db).inboxItems(pro.uid).get()).size).toBe(0);
  });
});
