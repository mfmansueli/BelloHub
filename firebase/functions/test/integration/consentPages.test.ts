import { createHash, randomBytes, randomUUID } from 'node:crypto';

import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import { consentContentHash } from '../../src/contracts/forms.js';
import { consentPagePath } from '../../src/lib/consentPages.js';
import { refs, ts } from '../../src/lib/store.js';
import { cancelFormLink } from '../../src/owner/cancelFormLink.js';
import { createFormLink } from '../../src/owner/createFormLink.js';
import { deleteAccount } from '../../src/owner/deleteAccount.js';
import { putConsentPages } from '../../src/owner/putConsentPages.js';
import { getConsentPage } from '../../src/public/getConsentPage.js';
import { getFormLinkContext } from '../../src/public/getFormLinkContext.js';
import { createTestEnv, resetEmulators } from '../support/env.js';
import { captureWorld, ownerContext, restoreWorld, seedProfessional } from '../support/seed.js';
import type { Professional, World } from '../support/seed.js';

// D227, D229 (forms plan P3): her consent as her own document. The pages go up once, named by their SHA-256, under her
// uid; a link to a consent with a document needs every page stored; the client's page gets them one by one through
// its token, and her pages go with her account.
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
  env.clock.set(Date.UTC(2026, 11, 9, 15, 0));
  env.logs.entries.length = 0;
  env.appStore.configured = true;
  await restoreWorld(env, world);
  await refs(env.deps.db).account(pro.uid).update({ plan: { state: 'active', expiresAt: ts(env.clock.now() + 30 * DAY), source: 'appStore' } });
});

const owner = () => ownerContext(pro.uid);

/** A small JPEG-looking page: the FF D8 FF start and random bytes. */
function makePage(size = 2048): { bytes: Buffer; sha256: string; data: string } {
  const bytes = Buffer.concat([Buffer.from([0xff, 0xd8, 0xff, 0xe0]), randomBytes(size)]);
  return { bytes, sha256: createHash('sha256').update(bytes).digest('hex'), data: bytes.toString('base64') };
}

function documentConsent(pages: { sha256: string }[], extra: Record<string, unknown> = {}) {
  const document = { fileName: 'termo-peeling.pdf', pages: pages.map((page) => ({ sha256: page.sha256, width: 1240, height: 1600 })) };
  const imageUse = 'I allow photos of my treatment in her portfolio.';
  return {
    consentID: '7B1B2C3D-4E5F-4A6B-8C7D-8E9F0A1B2C3D',
    version: 1,
    title: 'Chemical peel',
    text: '',
    textHash: consentContentHash({ text: '', imageUse, document }),
    asksSelfie: false,
    imageUse,
    asksInitials: true,
    document,
    ...extra
  };
}

function tokenOf(url: string): string {
  const match = /\/f\/([A-Za-z0-9_-]{22})$/.exec(url);
  if (!match?.[1]) throw new Error(`not a form link: ${url}`);
  return match[1];
}

const put = (pages: { sha256: string; data?: string }[], context = owner()) => env.call(putConsentPages, { pages }, context) as Promise<{ missing: string[] }>;
const page = (token: string, index: number) => env.call(getConsentPage, { token, page: index }) as Promise<{ contentType: string; data: string }>;

describe('putConsentPages', () => {
  it('stores each page once under her uid, named by its hash, and says which ones it does not have', async () => {
    const first = makePage();
    const second = makePage();

    expect(await put([{ sha256: first.sha256 }, { sha256: second.sha256 }])).toEqual({ missing: [first.sha256, second.sha256] });
    expect(await put([{ sha256: first.sha256, data: first.data }])).toEqual({ missing: [] });
    expect(await put([{ sha256: first.sha256 }, { sha256: second.sha256 }])).toEqual({ missing: [second.sha256] });
    expect(await put([{ sha256: first.sha256, data: first.data }])).toEqual({ missing: [] });

    expect(await env.deps.blobs.get(consentPagePath(pro.uid, first.sha256))).toEqual(first.bytes);
  });

  it('refuses a page whose bytes are not its hash, that is not a JPEG, or that is too big', async () => {
    const real = makePage();
    const other = makePage();
    await expect(put([{ sha256: other.sha256, data: real.data }])).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    const png = Buffer.from([0x89, 0x50, 0x4e, 0x47, 1, 2, 3]);
    await expect(put([{ sha256: createHash('sha256').update(png).digest('hex'), data: png.toString('base64') }])).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    const big = makePage(601 * 1024);
    await expect(put([{ sha256: big.sha256, data: big.data }])).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    const five = [makePage(), makePage(), makePage(), makePage(), makePage()];
    await expect(put(five.map(({ sha256, data }) => ({ sha256, data })))).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
  });

  it('needs an active plan (PRO_REQUIRED) and logs counts only', async () => {
    const one = makePage();
    await put([{ sha256: one.sha256, data: one.data }]);
    expect(JSON.stringify(env.logs.entries)).not.toContain(one.data.slice(0, 40));
    await refs(env.deps.db).account(pro.uid).update({ plan: { state: 'expired', expiresAt: ts(env.clock.now() - DAY), source: 'appStore' } });
    await expect(put([{ sha256: one.sha256 }])).rejects.toMatchObject({ code: 'PRO_REQUIRED' });
  });
});

describe('a consent with her document (D227)', () => {
  it('needs every page stored before the link, then serves each page through the token', async () => {
    const pages = [makePage(), makePage()];
    const consent = documentConsent(pages);
    await put([{ sha256: pages[0]!.sha256, data: pages[0]!.data }]);
    await expect(env.call(createFormLink, { linkId: randomUUID(), consent }, owner())).rejects.toMatchObject({ code: 'NOT_FOUND' });

    await put([{ sha256: pages[1]!.sha256, data: pages[1]!.data }]);
    const made = (await env.call(createFormLink, { linkId: randomUUID(), consent }, owner())) as { url: string };
    const token = tokenOf(made.url);

    const context = (await env.call(getFormLinkContext, { token })) as { content: Record<string, unknown> };
    expect(context.content).toEqual({ kind: 'consent', consent });
    expect(await page(token, 0)).toEqual({ contentType: 'image/jpeg', data: pages[0]!.data });
    expect(await page(token, 1)).toEqual({ contentType: 'image/jpeg', data: pages[1]!.data });
    await expect(page(token, 2)).rejects.toMatchObject({ code: 'NOT_FOUND' });
  });

  it('serves no page for a consent without a document, an unknown token or an expired link', async () => {
    const text = 'Her words.';
    const plain = { consentID: '7B1B2C3D-4E5F-4A6B-8C7D-8E9F0A1B2C3D', version: 1, title: 'Peel', text, textHash: consentContentHash({ text }), asksSelfie: false };
    const made = (await env.call(createFormLink, { linkId: randomUUID(), consent: plain }, owner())) as { url: string };
    await expect(page(tokenOf(made.url), 0)).rejects.toMatchObject({ code: 'NOT_FOUND' });
    await expect(page('AAAAAAAAAAAAAAAAAAAAAA', 0)).rejects.toMatchObject({ code: 'NOT_FOUND' });

    const one = makePage();
    await put([{ sha256: one.sha256, data: one.data }]);
    const withPage = (await env.call(createFormLink, { linkId: randomUUID(), consent: documentConsent([one]) }, owner())) as { url: string };
    env.clock.set(env.clock.now() + 31 * DAY);
    await expect(page(tokenOf(withPage.url), 0)).rejects.toMatchObject({ code: 'LINK_EXPIRED' });
  });

  it('says LINK_CANCELLED for a page of a link she cancelled (W8c)', async () => {
    const one = makePage();
    await put([{ sha256: one.sha256, data: one.data }]);
    const linkId = randomUUID();
    const withPage = (await env.call(createFormLink, { linkId, consent: documentConsent([one]) }, owner())) as { url: string };
    await env.call(cancelFormLink, { linkId }, owner());
    await expect(page(tokenOf(withPage.url), 0)).rejects.toMatchObject({ code: 'LINK_CANCELLED', details: { slug: pro.slug } });
  });

  it('refuses a hash that does not cover the image-use words and the pages, and initials without a document', async () => {
    const one = makePage();
    await put([{ sha256: one.sha256, data: one.data }]);
    const consent = documentConsent([one]);
    await expect(env.call(createFormLink, { linkId: randomUUID(), consent: { ...consent, imageUse: 'Other words.' } }, owner())).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
    const text = 'Her words.';
    const initialsOnText = { consentID: consent.consentID, version: 1, title: 'Peel', text, textHash: consentContentHash({ text }), asksSelfie: false, asksInitials: true };
    await expect(env.call(createFormLink, { linkId: randomUUID(), consent: initialsOnText }, owner())).rejects.toMatchObject({ code: 'INVALID_ARGUMENT' });
  });

  it('deletes her pages with her account and leaves another professional\'s', async () => {
    const mine = makePage();
    await put([{ sha256: mine.sha256, data: mine.data }]);
    const other = await seedProfessional(env, { uid: 'pro-other', slug: 'other-pro' });
    await refs(env.deps.db).account(other.uid).update({ plan: { state: 'active', expiresAt: ts(env.clock.now() + 30 * DAY), source: 'appStore' } });
    const theirs = makePage();
    await put([{ sha256: theirs.sha256, data: theirs.data }], ownerContext(other.uid));

    await env.call(deleteAccount, { confirm: true }, owner());

    expect(await env.deps.blobs.exists(consentPagePath(pro.uid, mine.sha256))).toBe(false);
    expect(await env.deps.blobs.exists(consentPagePath(other.uid, theirs.sha256))).toBe(true);
  });
});
