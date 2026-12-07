import { Timestamp } from 'firebase-admin/firestore';
import { describe, expect, it } from 'vitest';

import { CONSENT, REQUEST, SIZE } from '../../src/config/limits.js';
import { EnvelopeSchema, MAILBOX_KINDS } from '../../src/contracts/common.js';
import { consentTextHash, PublicConsentSchema, PublicFormSchema, requestSlots } from '../../src/contracts/forms.js';
import { createFormLink, deleteClientServerData } from '../../src/contracts/owner.js';
import { IntakePublishSchema } from '../../src/contracts/profile.js';
import { envelopeKindFor, isSameFormLink, itemDecision } from '../../src/lib/formLinks.js';
import { pushDelivery } from '../../src/lib/notificationPrefs.js';
import { buildFcmMessage } from '../../src/push/fcmMessage.js';
import { PUSH_ALERT_KEYS, publishedPushKeys } from '../../src/push/PushSender.js';

// D188 (forms-documents-2026-12, F1): photo and file requests, consents by link, the new sealed kinds and the link
// limits (SEC-09). The app's `FormRequestRules`, `ConsentTextHash` and payload readers hold the same shapes.

const FORM_ID = '6A1B2C3D-4E5F-4A6B-8C7D-8E9F0A1B2C3D';
const LINK = '8b1f0c2e-3d4a-4b5c-9d6e-7f8091a2b3c4';

const textQuestion = { id: 'A0000000-0000-4000-8000-000000000001', text: 'How does your skin feel?', kind: 'text', isRequired: true, options: [] };
const photoQuestion = (count = 2, overrides: Record<string, unknown> = {}) => ({
  id: 'A0000000-0000-4000-8000-000000000002',
  text: 'Your face today, from the front',
  kind: 'photo',
  isRequired: true,
  options: [],
  photo: { purpose: 'before', count, showsTips: true },
  ...overrides
});
const fileQuestion = (count = 1, id = 'A0000000-0000-4000-8000-000000000003') => ({
  id,
  text: 'Recent exams',
  kind: 'file',
  isRequired: false,
  options: [],
  file: { count }
});

function makeForm(questions: unknown[]) {
  return { formID: FORM_ID, version: 1, title: 'Before your procedure', details: '', questions };
}

function makeConsent(text = 'I agree to the procedure.\nI was told about the risks.', overrides: Record<string, unknown> = {}) {
  return { consentID: FORM_ID, version: 3, title: 'Microblading consent', text, textHash: consentTextHash(text), asksSelfie: true, ...overrides };
}

describe('photo and file requests in a published form (D188, C1-C2)', () => {
  it('accepts a photo request with its purpose, count and tips, and a file request with its count', () => {
    const form = makeForm([textQuestion, photoQuestion(4), fileQuestion(3)]);
    expect(PublicFormSchema.safeParse(form).success).toBe(true);
    expect(requestSlots(PublicFormSchema.parse(form))).toEqual({ photos: 4, files: 3 });
    expect(requestSlots(PublicFormSchema.parse(makeForm([textQuestion])))).toEqual({ photos: 0, files: 0 });
  });

  it('carries how to take the photos (D199), trimmed, up to the length of a question, and only as text', () => {
    const withDetails = photoQuestion(2, { photo: { purpose: 'before', count: 2, showsTips: true, details: '  From the front and each side, in daylight  ' } });
    const parsed = PublicFormSchema.parse(makeForm([withDetails]));
    expect(parsed.questions[0]?.photo?.details).toBe('From the front and each side, in daylight');
    expect(PublicFormSchema.safeParse(makeForm([photoQuestion(1)])).success).toBe(true);
    const tooLong = photoQuestion(1, { photo: { purpose: 'before', count: 1, showsTips: true, details: 'x'.repeat(REQUEST.photoDetailsChars + 1) } });
    expect(PublicFormSchema.safeParse(makeForm([tooLong])).success).toBe(false);
    const notText = photoQuestion(1, { photo: { purpose: 'before', count: 1, showsTips: true, details: 7 } });
    expect(PublicFormSchema.safeParse(makeForm([notText])).success).toBe(false);
  });

  it('refuses counts outside 1-4 photos and 1-3 files, an unknown purpose and extra keys', () => {
    for (const bad of [
      photoQuestion(0),
      photoQuestion(REQUEST.photoCount + 1),
      photoQuestion(1, { photo: { purpose: 'reference', count: 1, showsTips: true } }),
      photoQuestion(1, { photo: { purpose: 'before', count: 1, showsTips: true, values: [] } }),
      fileQuestion(REQUEST.fileCount + 1),
      fileQuestion(0)
    ]) {
      expect(PublicFormSchema.safeParse(makeForm([bad])).success).toBe(false);
    }
  });

  it('keeps a request on its own kind: no photo on a text question, none missing on a photo question, no options', () => {
    expect(PublicFormSchema.safeParse(makeForm([{ ...textQuestion, photo: { purpose: 'before', count: 1, showsTips: true } }])).success).toBe(false);
    const { photo: _photo, ...bare } = photoQuestion();
    expect(PublicFormSchema.safeParse(makeForm([bare])).success).toBe(false);
    expect(PublicFormSchema.safeParse(makeForm([{ ...fileQuestion(), photo: { purpose: 'after', count: 1, showsTips: false } }])).success).toBe(false);
    expect(PublicFormSchema.safeParse(makeForm([photoQuestion(1, { options: [{ id: 'B0000000-0000-4000-8000-000000000001', text: 'x' }] })])).success).toBe(false);
  });

  it('caps a form at twenty photos and files in all (form import fidelity, C4; was ten)', () => {
    const ids = Array.from({ length: 8 }, (_, index) => `A0000000-0000-4000-8000-00000000010${String(index)}`);
    const full = makeForm([
      photoQuestion(6),
      photoQuestion(6, { id: ids[0] }),
      photoQuestion(2, { id: ids[1] }),
      fileQuestion(3),
      fileQuestion(3, ids[2])
    ]);
    expect(REQUEST.itemsPerForm).toBe(20);
    expect(PublicFormSchema.safeParse(full).success).toBe(true);
    const over = makeForm([...full.questions, fileQuestion(1, ids[3])]);
    expect(PublicFormSchema.safeParse(over).success).toBe(false);
  });
});

describe('a consent by link (D188, G; D191)', () => {
  it('hashes the exact UTF-8 bytes like the app (the same pinned vector as ConsentTextTests)', () => {
    expect(consentTextHash('abc')).toBe('ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
    expect(consentTextHash('Autorizo a aplicação.\nAssinatura')).toBe('51499cd00a8904024fc0ad2eeeeb77c9fbe716d1cbdb7475b84509409b2e9916');
  });

  it('accepts her words with their hash, and refuses a hash of other words, an empty or too long text, extra keys', () => {
    expect(PublicConsentSchema.safeParse(makeConsent()).success).toBe(true);
    expect(PublicConsentSchema.safeParse(makeConsent('Mine', { textHash: consentTextHash('Other') })).success).toBe(false);
    expect(PublicConsentSchema.safeParse(makeConsent('', { textHash: consentTextHash('') })).success).toBe(false);
    const long = 'a'.repeat(CONSENT.textChars + 1);
    expect(PublicConsentSchema.safeParse(makeConsent(long)).success).toBe(false);
    expect(PublicConsentSchema.safeParse({ ...makeConsent(), clientName: 'Ana' }).success).toBe(false);
  });

  it('keeps her words exactly as sent: never cleaned, so the hash still matches', () => {
    const spaced = '  Line one\n\n  Line two  ';
    expect(PublicConsentSchema.parse(makeConsent(spaced)).text).toBe(spaced);
  });

  it('makes a link for a form or a consent, never both; a visit is a time and a zone only', () => {
    const input = createFormLink.input;
    expect(input.safeParse({ linkId: LINK, consent: makeConsent() }).success).toBe(true);
    expect(input.safeParse({ linkId: LINK, consent: makeConsent(), form: makeForm([textQuestion]) }).success).toBe(false);
    expect(input.safeParse({ linkId: LINK, form: makeForm([textQuestion]), visit: { startsAt: '2026-12-10T13:00:00.000Z', timeZone: 'America/Sao_Paulo' } }).success).toBe(true);
    expect(input.safeParse({ linkId: LINK, visit: { startsAt: '2026-12-10T13:00:00.000Z', timeZone: 'America/Sao_Paulo', serviceName: 'Botox' } }).success).toBe(false);
  });

  it('a consent link takes a signature; it is the same link again only with the same words', () => {
    expect(envelopeKindFor('consent')).toBe('consentSignature');
    const existing = { ownerUid: 'pro', kind: 'consent' as const, consent: PublicConsentSchema.parse(makeConsent()) };
    expect(isSameFormLink(existing, 'pro', undefined, PublicConsentSchema.parse(makeConsent()))).toBe(true);
    expect(isSameFormLink(existing, 'pro', undefined, PublicConsentSchema.parse(makeConsent('New words')))).toBe(false);
    expect(isSameFormLink(existing, 'pro', undefined)).toBe(false);
  });
});

describe('the new sealed kinds (D188)', () => {
  const envelope = (kind: string, ct = 'A'.repeat(40)) => ({
    v: 1, suite: 'hpke-x25519-hkdf-sha256-chacha20poly1305', keyId: 'abcdefghijk', kind, itemId: LINK, enc: 'A'.repeat(43), ct
  });

  it('accepts formPhoto, formFile and consentSignature envelopes', () => {
    expect(MAILBOX_KINDS).toEqual(['intake', 'checkin', 'datarequest', 'form', 'avatar', 'formPhoto', 'formFile', 'consentSignature']);
    for (const kind of ['formPhoto', 'formFile', 'consentSignature']) expect(EnvelopeSchema.safeParse(envelope(kind)).success).toBe(true);
    expect(EnvelopeSchema.safeParse(envelope('video')).success).toBe(false);
  });

  it('sizes each kind for what it carries, and a file envelope fits the string bound', () => {
    expect(SIZE.formPhotoBytes).toBeGreaterThan(Math.ceil((REQUEST.photoBytes * 4) / 3));
    expect(SIZE.formFileBytes).toBeGreaterThan(Math.ceil((REQUEST.fileBytes * 4) / 3));
    expect(SIZE.consentSignatureBytes).toBeGreaterThan(Math.ceil(((CONSENT.signatureBytes + CONSENT.selfieBytes) * 4) / 3));
    expect(SIZE.formPhotoBytes).toBeGreaterThan(SIZE.inlineBytes);
    const fullFile = 'A'.repeat(Math.floor(((SIZE.formFileBytes + SIZE.envelopeSlackBytes) * 4) / 3));
    expect(EnvelopeSchema.safeParse(envelope('formFile', fullFile)).success).toBe(true);
  });

  it('deletes a client\'s form links by id with her other data', () => {
    expect(deleteClientServerData.input.safeParse({ formLinkIds: [LINK] }).success).toBe(true);
    expect(deleteClientServerData.input.safeParse({ formLinkIds: ['nope'] }).success).toBe(false);
  });
});

describe('link limits for photos and files (SEC-09)', () => {
  const link = (overrides: Record<string, unknown> = {}) => ({ kind: 'custom' as const, photoSlots: 2, fileSlots: 1, ...overrides });
  const ITEM = '00000000-0000-4000-8000-000000000101';

  it('takes as many of each kind as the form asks for, then RATE_LIMITED', () => {
    expect(itemDecision(link(), 'formPhoto', ITEM, 'h1')).toEqual({ outcome: 'open' });
    const full = link({ items: { a: { kind: 'formPhoto', ctHash: 'x' }, b: { kind: 'formPhoto', ctHash: 'y' } } });
    expect(itemDecision(full, 'formPhoto', ITEM, 'h1')).toEqual({ outcome: 'refused', code: 'RATE_LIMITED', maxItems: 2 });
    expect(itemDecision(full, 'formFile', ITEM, 'h1')).toEqual({ outcome: 'open' });
  });

  it('refuses a kind the form never asks for, and any item on a health or consent link (KIND_MISMATCH)', () => {
    expect(itemDecision(link({ fileSlots: undefined }), 'formFile', ITEM, 'h')).toMatchObject({ code: 'KIND_MISMATCH' });
    expect(itemDecision({ kind: 'health' }, 'formPhoto', ITEM, 'h')).toMatchObject({ code: 'KIND_MISMATCH' });
    expect(itemDecision({ kind: 'consent', photoSlots: 3 }, 'formPhoto', ITEM, 'h')).toMatchObject({ code: 'KIND_MISMATCH' });
  });

  it('treats the same envelope again as taken, another under a known id or after the answer as ALREADY_ANSWERED', () => {
    const taken = link({ items: { [ITEM]: { kind: 'formPhoto', ctHash: 'h1' } }, answeredAt: Timestamp.fromMillis(1) });
    expect(itemDecision(taken, 'formPhoto', ITEM, 'h1')).toEqual({ outcome: 'same' });
    expect(itemDecision(taken, 'formPhoto', ITEM, 'h2')).toMatchObject({ code: 'ALREADY_ANSWERED' });
    expect(itemDecision(taken, 'formPhoto', '00000000-0000-4000-8000-000000000102', 'h3')).toMatchObject({ code: 'ALREADY_ANSWERED' });
  });
});

describe('pushes for the new kinds (D188, D67)', () => {
  const now = Date.UTC(2026, 11, 6, 15, 0);

  it('only wakes the app for a photo or a file; the answer rings once', () => {
    for (const mailboxKind of ['formPhoto', 'formFile'] as const) {
      expect(pushDelivery(undefined, { kind: 'mailbox', id: 'i' }, now, { mailboxKind })).toBe('silent');
    }
    expect(pushDelivery(undefined, { kind: 'mailbox', id: 'i' }, now, { mailboxKind: 'form' })).toBe('alert');
    expect(pushDelivery(undefined, { kind: 'mailbox', id: 'i' }, now, { mailboxKind: 'consentSignature' })).toBe('alert');
  });

  it('says a consent was signed with its own generic key, never who or which', () => {
    const message = buildFcmMessage('t'.repeat(40), { kind: 'mailbox', id: 'item-1', mailboxEvent: 'signed' });
    expect(message.apns?.payload?.aps.alert).toEqual({ locKey: 'push.mailbox.signed' });
    expect(message.data).toEqual({ kind: 'mailbox', id: 'item-1', alerted: '1' });
    expect(PUSH_ALERT_KEYS['mailbox.signed']).toBe('push.mailbox.signed');
    expect(publishedPushKeys()).toContain('push.mailbox.signed');
  });
});

describe('the consent a booking asks for (G7, D200)', () => {
  const template = { questions: [{ key: 'allergies' }] };

  it('publishes her consent with the health form, hash checked, and keeps a form without one as before', () => {
    expect(IntakePublishSchema.safeParse({ formVersion: 2, template, consent: makeConsent() }).success).toBe(true);
    expect(IntakePublishSchema.safeParse({ formVersion: 2, template }).success).toBe(true);
    expect(IntakePublishSchema.safeParse({ formVersion: 2, template, consent: makeConsent('Words', { textHash: consentTextHash('Other') }) }).success).toBe(false);
    expect(IntakePublishSchema.safeParse({ formVersion: 2, template, consent: { en: { text: 'An older consent map' } } }).success).toBe(false);
  });
});
