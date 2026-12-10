import { Timestamp } from 'firebase-admin/firestore';
import { describe, expect, it } from 'vitest';

import { CONSENT, FORM, PREFILL } from '../../src/config/limits.js';
import {
  NO_OPTION_ID,
  PrefillSchema,
  PublicConsentSchema,
  PublicFormSchema,
  YES_OPTION_ID,
  consentContentHash,
  consentTextHash
} from '../../src/contracts/forms.js';
import { FORM_LINK_OPENS_PER_CALL, createFormLink, getFormLinkOpens, putConsentPages } from '../../src/contracts/owner.js';
import { consentPagePath, pageProblem } from '../../src/lib/consentPages.js';
import { sha256Hex, sha256HexBytes } from '../../src/lib/crypto.js';
import { getFormLinkContext, submitSealed } from '../../src/contracts/public.js';
import { canonicalJson, envelopeKindFor, formLinkTimes, formLinkToken, formLinkTokenHash, isFirstOpening, isSameFormLink, openedLinks } from '../../src/lib/formLinks.js';
import { pushDelivery } from '../../src/lib/notificationPrefs.js';
import { buildFcmMessage } from '../../src/push/fcmMessage.js';

// FORMS-B (docs/plans/forms-link-contract.md): the published form the page gets is checked strictly, so a points
// form can never leak its values, indicators or ranges to the client, and the link's pure rules.

const DAY = 86_400_000;
const FORM_ID = '6A1B2C3D-4E5F-4A6B-8C7D-8E9F0A1B2C3D';

function makeForm(overrides: Record<string, unknown> = {}) {
  return {
    formID: FORM_ID,
    version: 2,
    title: 'Skin check',
    details: 'A few questions before your visit.',
    questions: [
      { id: 'A0000000-0000-4000-8000-000000000001', text: 'How does your skin feel?', kind: 'text', isRequired: true, options: [] },
      {
        id: 'A0000000-0000-4000-8000-000000000002',
        text: 'Skin type',
        kind: 'single',
        isRequired: false,
        options: [
          { id: 'B0000000-0000-4000-8000-000000000001', text: 'Dry' },
          { id: 'B0000000-0000-4000-8000-000000000002', text: 'Oily' }
        ]
      },
      {
        id: 'a0000000-0000-4000-8000-000000000003',
        text: 'Any allergies?',
        kind: 'yesNo',
        isRequired: true,
        options: [
          { id: YES_OPTION_ID, text: '' },
          { id: NO_OPTION_ID, text: '' }
        ]
      },
      { id: 'a0000000-0000-4000-8000-000000000004', text: 'Hours of sleep', kind: 'number', isRequired: false, options: [] }
    ],
    ...overrides
  };
}

const parse = (value: unknown) => PublicFormSchema.safeParse(value);
const question = (index: number) => makeForm().questions[index] as Record<string, unknown>;

describe('PublicFormWire (the published form)', () => {
  it('accepts the JSON of the app\'s PublicForm, with UUIDs in either case, and keeps the ids as sent', () => {
    const parsed = parse(makeForm());

    expect(parsed.success).toBe(true);
    expect(parsed.data?.formID).toBe(FORM_ID);
    expect(parsed.data?.questions[2]?.id).toBe('a0000000-0000-4000-8000-000000000003');
  });

  it('accepts the fixed yes/no ids in lower case too', () => {
    const lower = makeForm({
      questions: [{ ...question(2), options: [{ id: YES_OPTION_ID.toLowerCase(), text: '' }, { id: NO_OPTION_ID.toLowerCase(), text: '' }] }]
    });

    expect(parse(lower).success).toBe(true);
  });

  it.each([
    ['values on an option', { questions: [{ ...question(1), options: [{ id: 'B0000000-0000-4000-8000-000000000001', text: 'Dry', values: [{ indicatorID: FORM_ID, points: 3 }] }, { id: 'B0000000-0000-4000-8000-000000000002', text: 'Oily' }] }] }],
    ['indicators on the form', { indicators: [{ id: FORM_ID, name: 'Total', ranges: [] }] }],
    ['ranges on the form', { ranges: [{ start: 0, name: 'Low' }] }],
    ['a result on the form', { result: 'High' }],
    ['scoresPoints on the form', { scoresPoints: true }],
    ['an extra key on a question', { questions: [{ ...question(0), points: 3 }] }]
  ])('refuses %s', (_label, overrides) => {
    expect(parse(makeForm(overrides)).success).toBe(false);
  });

  it('refuses ids that are not UUIDs and a version below 1', () => {
    expect(parse(makeForm({ formID: 'form-1' })).success).toBe(false);
    expect(parse(makeForm({ version: 0 })).success).toBe(false);
    expect(parse(makeForm({ version: 1.5 })).success).toBe(false);
  });

  it('holds the limits of the contract: 80, 400, 240 and 120 characters, 50 questions, 20 options', () => {
    expect(parse(makeForm({ title: 'x'.repeat(FORM.titleChars) })).success).toBe(true);
    expect(parse(makeForm({ title: 'x'.repeat(FORM.titleChars + 1) })).success).toBe(false);
    expect(parse(makeForm({ title: '' })).success).toBe(false);
    expect(parse(makeForm({ details: '' })).success).toBe(true);
    expect(parse(makeForm({ details: 'x'.repeat(FORM.detailsChars + 1) })).success).toBe(false);
    expect(parse(makeForm({ questions: [{ ...question(0), text: 'x'.repeat(FORM.questionChars + 1) }] })).success).toBe(false);
    const options = (count: number, text = 'x') =>
      Array.from({ length: count }, (_, index) => ({ id: `C0000000-0000-4000-8000-${String(index).padStart(12, '0')}`, text }));
    expect(parse(makeForm({ questions: [{ ...question(1), options: options(FORM.options) }] })).success).toBe(true);
    expect(parse(makeForm({ questions: [{ ...question(1), options: options(FORM.options + 1) }] })).success).toBe(false);
    expect(parse(makeForm({ questions: [{ ...question(1), options: options(2, 'x'.repeat(FORM.optionChars + 1)) }] })).success).toBe(false);
    const questions = (count: number) =>
      Array.from({ length: count }, (_, index) => ({ ...question(0), id: `D0000000-0000-4000-8000-${String(index).padStart(12, '0')}` }));
    expect(parse(makeForm({ questions: questions(FORM.questions) })).success).toBe(true);
    expect(parse(makeForm({ questions: questions(FORM.questions + 1) })).success).toBe(false);
    expect(parse(makeForm({ questions: [] })).success).toBe(false);
  });

  it('refuses options where the kind has none, a yes/no without the fixed ids, and a choice with one option', () => {
    expect(parse(makeForm({ questions: [{ ...question(0), options: [{ id: YES_OPTION_ID, text: 'Yes' }] }] })).success).toBe(false);
    expect(parse(makeForm({ questions: [{ ...question(3), options: [{ id: YES_OPTION_ID, text: '' }] }] })).success).toBe(false);
    expect(parse(makeForm({ questions: [{ ...question(2), options: [{ id: YES_OPTION_ID, text: 'Yes' }, { id: NO_OPTION_ID, text: 'No' }] }] })).success).toBe(false);
    expect(parse(makeForm({ questions: [{ ...question(2), options: [{ id: NO_OPTION_ID, text: '' }, { id: YES_OPTION_ID, text: '' }] }] })).success).toBe(false);
    expect(parse(makeForm({ questions: [{ ...question(1), options: [{ id: 'B0000000-0000-4000-8000-000000000001', text: 'Dry' }] }] })).success).toBe(false);
    expect(parse(makeForm({ questions: [{ ...question(1), kind: 'scale' }] })).success).toBe(false);
  });

  it('refuses two questions, or two options, with one id', () => {
    expect(parse(makeForm({ questions: [question(0), { ...question(3), id: String(question(0).id).toLowerCase() }] })).success).toBe(false);
    const option = { id: 'B0000000-0000-4000-8000-000000000001', text: 'Dry' };
    expect(parse(makeForm({ questions: [{ ...question(1), options: [option, { ...option, text: 'Oily' }] }] })).success).toBe(false);
  });

  it('is what createFormLink takes (or nothing, for the health form), with a lower-case link id', () => {
    const linkId = 'E1E2E3E4-0000-4000-8000-000000000001';
    expect(createFormLink.input.parse({ linkId, form: makeForm() }).linkId).toBe(linkId.toLowerCase());
    expect(createFormLink.input.safeParse({ linkId }).success).toBe(true);
    expect(createFormLink.input.safeParse({ linkId, form: makeForm(), clientName: 'Ana' }).success).toBe(false);
  });
});

describe('the sealed prefill on the wire (P9, W9, D253)', () => {
  const linkId = 'E1E2E3E4-0000-4000-8000-000000000001';
  const b64url = (bytes: number) => Buffer.alloc(bytes, 7).toString('base64url');
  const prefill = (ctBytes = 1040) => ({ v: 1, iv: b64url(PREFILL.ivBytes), ct: b64url(ctBytes) });

  it('takes an opaque prefill on a health link only', () => {
    expect(createFormLink.input.safeParse({ linkId, prefill: prefill() }).success).toBe(true);
    expect(createFormLink.input.safeParse({ linkId, form: makeForm(), prefill: prefill() }).success).toBe(false);
  });

  it('checks its shape and size, never what is inside', () => {
    expect(PrefillSchema.safeParse(prefill(PREFILL.plainBytes + PREFILL.tagBytes)).success).toBe(true);
    expect(PrefillSchema.safeParse(prefill(PREFILL.plainBytes + PREFILL.tagBytes + 3)).success).toBe(false);
    expect(PrefillSchema.safeParse({ ...prefill(), iv: b64url(16) }).success).toBe(false);
    expect(PrefillSchema.safeParse({ ...prefill(), v: 2 }).success).toBe(false);
    expect(PrefillSchema.safeParse({ ...prefill(), ct: 'not base64url!' }).success).toBe(false);
    expect(PrefillSchema.safeParse({ ...prefill(), key: b64url(32) }).success).toBe(false);
  });

  it('is served in the context with the time of the answer', () => {
    const shape = getFormLinkContext.output.shape;
    expect(shape.prefill.safeParse(prefill()).success).toBe(true);
    expect(shape.answeredAt.safeParse('2026-12-08T09:30:00.000Z').success).toBe(true);
    expect(shape.answeredAt.safeParse(undefined).success).toBe(true);
  });

  it('is ignored when the same link is asked again (the first one stays)', () => {
    expect(isSameFormLink({ ownerUid: 'u', kind: 'health' }, 'u', undefined)).toBe(true);
  });
});

describe('submitSealed input (FORMS-B)', () => {
  const envelope = {
    v: 1, suite: 'hpke-x25519-hkdf-sha256-chacha20poly1305', keyId: 'abcdefghijk', kind: 'form',
    itemId: 'E1E2E3E4-0000-4000-8000-000000000002', enc: 'a'.repeat(43), ct: 'b'.repeat(40)
  };

  it('takes the kind "form" and an optional link of "booking" or "form"', () => {
    const token = 'c'.repeat(22);
    expect(submitSealed.input.safeParse({ token, envelope }).success).toBe(true);
    expect(submitSealed.input.safeParse({ token, envelope, link: 'form' }).success).toBe(true);
    expect(submitSealed.input.safeParse({ token, envelope, link: 'booking' }).success).toBe(true);
    expect(submitSealed.input.safeParse({ token, envelope, link: 'portal' }).success).toBe(false);
  });
});

describe('the form link rules', () => {
  it('derives one 22-character token per link id, stable, and stores only a hash that is not a manage-token hash', () => {
    const token = formLinkToken('pepper', 'e1e2e3e4-0000-4000-8000-000000000001');

    expect(token).toMatch(/^[A-Za-z0-9_-]{22}$/);
    expect(formLinkToken('pepper', 'e1e2e3e4-0000-4000-8000-000000000001')).toBe(token);
    expect(formLinkToken('pepper', 'e1e2e3e4-0000-4000-8000-000000000002')).not.toBe(token);
    expect(formLinkToken('other pepper', 'e1e2e3e4-0000-4000-8000-000000000001')).not.toBe(token);
    expect(formLinkTokenHash(token)).toMatch(/^[0-9a-f]{64}$/);
    expect(formLinkTokenHash(token)).not.toContain(token);
  });

  it('expires a link thirty days after it was made and purges it seven days later (D132)', () => {
    const made = Date.UTC(2026, 10, 30, 12, 0);

    expect(formLinkTimes(made)).toEqual({ expiresAt: made + 30 * DAY, purgeAt: made + 37 * DAY });
  });

  it('takes a sealed "form" for her own form and a sealed "intake" for the health form', () => {
    expect(envelopeKindFor('custom')).toBe('form');
    expect(envelopeKindFor('health')).toBe('intake');
  });

  it('compares two forms by content, whatever the order of their keys', () => {
    const form = PublicFormSchema.parse(makeForm());
    const shuffled = Object.fromEntries(Object.entries(form).reverse()) as typeof form;

    expect(canonicalJson(shuffled)).toBe(canonicalJson(form));
    expect(isSameFormLink({ ownerUid: 'pro', kind: 'custom', form }, 'pro', shuffled)).toBe(true);
    expect(isSameFormLink({ ownerUid: 'pro', kind: 'custom', form }, 'pro', { ...form, title: 'Another' })).toBe(false);
    expect(isSameFormLink({ ownerUid: 'pro', kind: 'custom', form }, 'other', form)).toBe(false);
    expect(isSameFormLink({ ownerUid: 'pro', kind: 'custom', form }, 'pro', undefined)).toBe(false);
    expect(isSameFormLink({ ownerUid: 'pro', kind: 'health' }, 'pro', undefined)).toBe(true);
    expect(isSameFormLink({ ownerUid: 'pro', kind: 'health' }, 'pro', form)).toBe(false);
  });
});

describe('the push for an answer through a form link', () => {
  const night = {
    newBookings: true, cancellations: true, clientCheckIns: false, quietHours: { fromMinutes: 22 * 60, untilMinutes: 7 * 60 },
    timeZoneID: 'America/Sao_Paulo', updatedAt: Timestamp.fromMillis(0)
  };
  const noonInSaoPaulo = Date.UTC(2026, 9, 1, 15, 0);

  it('rings like a health form: her check-in switch does not silence it, her quiet hours do', () => {
    expect(pushDelivery(night, { kind: 'mailbox', id: 'i1' }, noonInSaoPaulo, { mailboxKind: 'form' })).toBe('alert');
    expect(pushDelivery(night, { kind: 'mailbox', id: 'i1' }, noonInSaoPaulo + 11 * 3_600_000, { mailboxKind: 'form' })).toBe('passive');
  });

  it('carries the same generic alert as every mailbox item: no client, no form', () => {
    const message = buildFcmMessage('t'.repeat(40), { kind: 'mailbox', id: 'i1' });

    expect(message.apns?.payload?.aps).toEqual({ alert: { locKey: 'push.mailbox.new' }, sound: 'default', contentAvailable: true });
    expect(message.data).toEqual({ kind: 'mailbox', id: 'i1', alerted: '1' });
  });
});

describe('a published consent with her document, initials and image use (D227, D228)', () => {
  const page = (fill: string) => ({ sha256: fill.repeat(64), width: 1240, height: 1600 });
  const base = { consentID: FORM_ID, version: 3, title: 'Chemical peel', asksSelfie: false };

  it('gives the same hash as the app (the vector pinned in BelloHubTests ConsentDocumentTests)', () => {
    const hash = consentContentHash({ text: 'Words.', imageUse: 'Photos of my treatment.', document: { pages: [page('a'), page('b')] } });
    expect(hash).toBe('37df5d33fa915a32bb954ac97bc929667d84435642905c73f6c2840bccd505a1');
  });

  it('keeps the text hash for words alone, and covers the image-use words and every page otherwise', () => {
    expect(consentContentHash({ text: 'Her words.' })).toBe(consentTextHash('Her words.'));
    const withImage = consentContentHash({ text: 'Her words.', imageUse: 'Photos for her page.' });
    expect(withImage).not.toBe(consentTextHash('Her words.'));
    const one = consentContentHash({ text: '', document: { pages: [page('a')] } });
    const two = consentContentHash({ text: '', document: { pages: [page('a'), page('b')] } });
    const swapped = consentContentHash({ text: '', document: { pages: [page('b'), page('a')] } });
    expect(new Set([one, two, swapped]).size).toBe(3);
  });

  it('matches the hash the app computes (the parts joined by U+001E)', () => {
    expect(consentContentHash({ text: 'A', imageUse: 'B', document: { pages: [page('c')] } })).toBe(sha256Hex(['A', 'image-use', 'B', 'page', 'c'.repeat(64)].join('\x1e')));
  });

  it('accepts a document with no words, initials and image use, with the hash of all of it', () => {
    const document = { fileName: 'termo.pdf', pages: [page('a'), page('b')] };
    const consent = { ...base, text: '', imageUse: 'Photos for her page.', asksInitials: true, document };
    expect(PublicConsentSchema.safeParse({ ...consent, textHash: consentContentHash(consent) }).success).toBe(true);
    expect(PublicConsentSchema.safeParse({ ...consent, textHash: consentTextHash('') }).success).toBe(false);
  });

  it('refuses no words and no document, initials without a document, and more than ten pages', () => {
    expect(PublicConsentSchema.safeParse({ ...base, text: '', textHash: consentTextHash('') }).success).toBe(false);
    const initials = { ...base, text: 'Words', asksInitials: true };
    expect(PublicConsentSchema.safeParse({ ...initials, textHash: consentContentHash(initials) }).success).toBe(false);
    const eleven = { ...base, text: '', document: { pages: Array.from({ length: CONSENT.documentPages + 1 }, () => page('a')) } };
    expect(PublicConsentSchema.safeParse({ ...eleven, textHash: consentContentHash(eleven) }).success).toBe(false);
  });

  it('takes at most four pages with data in one putConsentPages call, each named once', () => {
    const named = (fill: string, data?: string) => ({ sha256: fill.repeat(64), ...(data === undefined ? {} : { data }) });
    expect(putConsentPages.input.safeParse({ pages: [named('a', '/9j/'), named('b')] }).success).toBe(true);
    expect(putConsentPages.input.safeParse({ pages: ['a', 'b', 'c', 'd', 'e'].map((fill) => named(fill, '/9j/')) }).success).toBe(false);
    expect(putConsentPages.input.safeParse({ pages: [named('a'), named('a')] }).success).toBe(false);
    expect(putConsentPages.input.safeParse({ pages: [named('a', 'not base64!')] }).success).toBe(false);
  });

  it('keeps a page only when it is a JPEG within its size and its bytes are its hash', () => {
    const jpeg = Buffer.from([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3]);
    const hash = sha256HexBytes(jpeg);
    expect(pageProblem(jpeg, hash)).toBeNull();
    expect(pageProblem(jpeg, 'f'.repeat(64))).toBe('hashMismatch');
    expect(pageProblem(Buffer.from([0x89, 0x50, 0x4e]), hash)).toBe('notJpeg');
    expect(pageProblem(Buffer.alloc(CONSENT.pageBytes + 1, 0xff), hash)).toBe('tooLarge');
    expect(consentPagePath('uid-1', hash)).toBe(`consentPages/uid-1/${hash}.jpg`);
  });
});

describe('the opening of a form link (P6, D230)', () => {
  const at = (ms: number) => Timestamp.fromMillis(ms);
  const NOW = Date.UTC(2026, 11, 9, 9, 12);
  const link = (fields: Record<string, unknown>) => ({
    ownerUid: 'maria', tokenHash: 'h', kind: 'custom', formVersion: 1, createdAt: at(NOW - DAY), expiresAt: at(NOW + 29 * DAY),
    purgeAt: at(NOW + 36 * DAY), ...fields
  });
  const snapshot = (id: string, data?: Record<string, unknown>) => ({ id, exists: data !== undefined, data: () => data });

  it('keeps only the first opening, and none once the link is answered', () => {
    expect(isFirstOpening({})).toBe(true);
    expect(isFirstOpening({ openedAt: at(NOW) })).toBe(false);
    expect(isFirstOpening({ answeredAt: at(NOW) })).toBe(false);
  });

  it('answers only her own opened links, with the time and nothing else', () => {
    const opened = openedLinks([
      snapshot('a', link({ openedAt: at(NOW - 3_600_000) })),
      snapshot('b', link({})),
      snapshot('c', link({ ownerUid: 'someone else', openedAt: at(NOW) })),
      snapshot('d'),
      snapshot('e', link({ openedAt: at(NOW - 40 * DAY), purgeAt: at(NOW - 1) }))
    ] as never, 'maria', NOW);

    expect(opened).toEqual([{ linkId: 'a', openedAt: NOW - 3_600_000 }]);
  });

  it('takes one to a hundred link ids and answers a link id and a time per opened link', () => {
    const id = '0f0e0d0c-0b0a-4908-8706-050403020100';
    expect(getFormLinkOpens.input.safeParse({ linkIds: [id] }).success).toBe(true);
    expect(getFormLinkOpens.input.safeParse({ linkIds: [] }).success).toBe(false);
    expect(getFormLinkOpens.input.safeParse({ linkIds: Array.from({ length: FORM_LINK_OPENS_PER_CALL + 1 }, () => id) }).success).toBe(false);
    expect(getFormLinkOpens.input.safeParse({ linkIds: ['not-a-uuid'] }).success).toBe(false);
    expect(getFormLinkOpens.output.safeParse({ links: [{ linkId: id, openedAt: '2026-12-09T09:12:00.000Z' }] }).success).toBe(true);
    expect(getFormLinkOpens.output.safeParse({ links: [{ linkId: id, openedAt: '2026-12-09T09:12:00.000Z', client: 'Ana' }] }).success).toBe(false);
  });
});
