// D188 (F1): the shapes the page shares with the app and the server for photo and file requests, the authorization
// proof, and consents signed by link (D191): parsing the link, the item and signature payloads, and their rules.

import { describe, expect, it } from 'vitest';

import { parsePublicConsent, parsePublicForm, parseWireFormContext, parseWireFormLink, formLinkView } from '../../src/api/parse';
import type { PublicConsent, PublicForm, WireProfile } from '../../src/api/types';
import { PAYLOAD_LIMITS, paddingUnit } from '../../src/crypto/envelope';
import {
  AUTHORIZATION_TEXT_VERSION,
  REQUEST_LIMITS,
  acceptsFile,
  answerOf,
  asksForItems,
  buildFormItemPayload,
  buildFormPayload,
  itemKindOf,
  minutesFor,
  problemOf,
  requestCount,
  requestProblem,
} from '../../src/routes/form/customForm';
import { EMPTY_CONSENT, base64Bytes, buildConsentSignaturePayload, consentProblems } from '../../src/routes/form/payload';

const LINK = '8b1f0c2e-3d4a-4b5c-9d6e-7f8091a2b3c4';
const NOW = new Date('2026-12-06T10:00:00.000Z');

const wireForm = {
  formID: '6A1B2C3D-4E5F-4A6B-8C7D-8E9F0A1B2C3D',
  version: 1,
  title: 'Before your procedure',
  details: '',
  questions: [
    { id: 'Q1', text: 'What would you like?', kind: 'text', isRequired: true, options: [] },
    { id: 'Q2', text: 'Your face today', kind: 'photo', isRequired: true, options: [], photo: { purpose: 'progress', count: 2, showsTips: false } },
    { id: 'Q3', text: 'Recent exams', kind: 'file', isRequired: false, options: [], file: { count: 9 } },
    { id: 'Q4', text: 'A kind from a newer app', kind: 'video', isRequired: true, options: [] },
  ],
};

const consent: PublicConsent = {
  consentID: '7B1B2C3D-4E5F-4A6B-8C7D-8E9F0A1B2C3D',
  version: 2,
  title: 'Termo de consentimento',
  text: 'Eu autorizo.',
  textHash: 'a'.repeat(64),
  asksSelfie: true,
};

function form(): PublicForm {
  return parsePublicForm(wireForm);
}

describe('photo and file requests (D188, C1-C4)', () => {
  it('reads photo and file questions with their request, keeping counts within 1-4 and 1-3', () => {
    const questions = form().questions;
    expect(questions.map((question) => question.kind)).toEqual(['text', 'photo', 'file']);
    expect(questions[1]?.photo).toEqual({ purpose: 'progress', count: 2, showsTips: false });
    expect(questions[2]?.file).toEqual({ count: 3 });
    const bare = parsePublicForm({ ...wireForm, questions: [{ id: 'P', text: 'Hands', kind: 'photo', isRequired: true, options: [] }] });
    expect(bare.questions[0]?.photo).toEqual({ purpose: 'before', count: 1, showsTips: true });
  });

  it('reads how to take the photos (D199) when she wrote it, and leaves out a blank or a non-text one', () => {
    const read = (details: unknown) =>
      parsePublicForm({ ...wireForm, questions: [{ id: 'P', text: 'Face', kind: 'photo', isRequired: true, options: [], photo: { purpose: 'before', count: 1, showsTips: true, details } }] }).questions[0]?.photo;
    expect(read('From the front and each side, in daylight')?.details).toBe('From the front and each side, in daylight');
    expect(read('   ')).toEqual({ purpose: 'before', count: 1, showsTips: true });
    expect(read(7)).toEqual({ purpose: 'before', count: 1, showsTips: true });
  });

  it('never answers a request with words: it blocks only when required and nothing was sent', () => {
    const [, photo, file] = form().questions;
    if (!photo || !file) throw new Error('missing questions');
    expect(answerOf(photo, 'words', 'en')).toBeNull();
    expect(problemOf(photo, undefined, 'en')).toBeNull();
    expect(requestProblem(photo, 0)).toBe('required');
    expect(requestProblem(photo, 1)).toBeNull();
    expect(requestProblem(file, 0)).toBeNull();
    expect(requestCount(photo)).toBe(2);
    expect(itemKindOf(photo)).toBe('formPhoto');
    expect(itemKindOf(file)).toBe('formFile');
    expect(asksForItems(form())).toBe(true);
    expect(minutesFor(form())).toBe(2);
  });

  it('takes a PDF or a photo up to 10 MB as a file', () => {
    expect(acceptsFile('application/pdf', 1000)).toBe(true);
    expect(acceptsFile('IMAGE/HEIC', 1000)).toBe(true);
    expect(acceptsFile('application/zip', 1000)).toBe(false);
    expect(acceptsFile('application/pdf', REQUEST_LIMITS.fileBytes + 1)).toBe(false);
    expect(acceptsFile('application/pdf', 0)).toBe(false);
  });

  it('builds one payload per item: a photo with its purpose, a file with its name and type', () => {
    const [, photo, file] = form().questions;
    if (!photo || !file) throw new Error('missing questions');
    expect(buildFormItemPayload({ linkId: LINK, question: photo, index: 1, contentType: 'image/png', data: 'AAAA', now: NOW })).toEqual({
      schema: 1, linkId: LINK, questionID: 'Q2', index: 1, purpose: 'progress', contentType: 'image/jpeg', data: 'AAAA', submittedAt: NOW.toISOString(),
    });
    const sent = buildFormItemPayload({ linkId: LINK, question: file, index: 0, contentType: 'Application/PDF', data: 'AAAA', fileName: 'exams.pdf', now: NOW });
    expect(sent).toMatchObject({ fileName: 'exams.pdf', contentType: 'application/pdf' });
    expect(sent).not.toHaveProperty('purpose');
    const text = form().questions[0];
    if (!text) throw new Error('missing question');
    expect(() => buildFormItemPayload({ linkId: LINK, question: text, index: 0, contentType: 'x', data: 'A', now: NOW })).toThrow();
  });

  it('lists the items and the authorization proof in the answer, and leaves both out when there are none', () => {
    const items = [{ itemId: '00000000-0000-4000-8000-000000000101', questionID: 'Q2', kind: 'photo' as const }];
    const payload = buildFormPayload(form(), { Q1: 'Fuller brows' }, { linkId: LINK, localeId: 'pt-BR', now: NOW, items, authorizedAt: NOW });
    expect(payload.items).toEqual(items);
    expect(payload.authorization).toEqual({ textVersion: AUTHORIZATION_TEXT_VERSION, agreedAt: NOW.toISOString() });
    expect(payload.answers).toEqual([{ questionID: 'Q1', value: { text: 'Fuller brows' } }]);
    const plain = buildFormPayload(form(), {}, { linkId: LINK, localeId: 'en', now: NOW });
    expect(plain).not.toHaveProperty('items');
    expect(plain).not.toHaveProperty('authorization');
  });

  it('seals items and signatures in 16 KiB blocks under the same caps as the server', () => {
    expect(paddingUnit('formPhoto', false)).toBe(16 * 1024);
    expect(paddingUnit('consentSignature', false)).toBe(16 * 1024);
    expect(PAYLOAD_LIMITS.formPhoto).toBe(4 * 1024 * 1024 + 64 * 1024);
    expect(PAYLOAD_LIMITS.formFile).toBe(14 * 1024 * 1024);
    expect(PAYLOAD_LIMITS.consentSignature).toBe(640 * 1024);
  });
});

describe('a consent signed by link (D188 G, D191)', () => {
  const profile = { slug: 'maria', displayName: 'Maria Souza', locales: ['pt-BR'] } as unknown as WireProfile;

  it('reads a consent link with its words kept exactly, and the visit it was sent for', () => {
    const wire = parseWireFormLink({
      linkId: LINK, slug: 'maria', expiresAt: '2027-01-05T10:00:00.000Z', answered: false,
      professional: { displayName: 'Maria Souza', locales: ['pt-BR'] },
      inboxKey: { keyId: 'abcdefghijk', alg: 'hpke-v1', pub: 'A'.repeat(43) },
      visit: { startsAt: '2026-12-10T13:00:00.000Z', timeZone: 'America/Sao_Paulo' },
      content: { kind: 'consent', consent: { ...consent, text: '  Eu autorizo.\n\n' } },
    });
    const view = formLinkView(wire, profile as never);
    expect(view.visit).toEqual({ startsAt: '2026-12-10T13:00:00.000Z', timeZone: 'America/Sao_Paulo' });
    expect(view.content).toEqual({ kind: 'consent', consent: { ...consent, text: '  Eu autorizo.\n\n' } });
    expect(() => parsePublicConsent({ ...consent, textHash: 'nope' })).toThrow();
    expect(() => parsePublicConsent({ ...consent, text: '' })).toThrow();
  });

  it('asks for the box, a full name, the guardian relation for a minor, the drawing and the selfie when asked', () => {
    expect(consentProblems(EMPTY_CONSENT, consent)).toEqual(['agree', 'name', 'signature', 'selfie']);
    const minor = { ...EMPTY_CONSENT, agreed: true, signedName: 'Ana Souza', isForMinor: true, signaturePng: 'iVBORw0=' };
    expect(consentProblems(minor, consent)).toEqual(['relation', 'selfie']);
    expect(consentProblems({ ...minor, relation: 'mother' }, { ...consent, asksSelfie: false })).toEqual([]);
    expect(consentProblems({ ...minor, relation: 'mother', signedName: 'Ana' }, { ...consent, asksSelfie: false })).toEqual(['name']);
    const tooBig = 'A'.repeat(Math.ceil((64 * 1024 * 4) / 3) + 8);
    expect(consentProblems({ ...minor, relation: 'mother', signaturePng: tooBig }, { ...consent, asksSelfie: false })).toEqual(['signature']);
    expect(base64Bytes('AAAA')).toBe(3);
    expect(base64Bytes('AA==')).toBe(1);
  });

  it('builds the signature with the words it echoes, the guardian for a minor, and the selfie only when asked', () => {
    const state = { agreed: true, agreedAt: NOW, signedName: ' Ana  Souza ', isForMinor: true, relation: 'father' as const, signaturePng: 'iVBO', selfieJpeg: '/9j/' };
    const payload = buildConsentSignaturePayload(state, consent, { linkId: LINK, localeId: 'pt-BR', now: NOW });
    expect(payload).toEqual({
      schema: 1, linkId: LINK, consentID: consent.consentID, version: 2, textHash: consent.textHash, localeId: 'pt-BR',
      signedName: 'Ana  Souza', guardian: { name: 'Ana  Souza', relation: 'father' }, signaturePng: 'iVBO', selfieJpeg: '/9j/',
      agreedAt: NOW.toISOString(), submittedAt: NOW.toISOString(),
    });
    const adult = buildConsentSignaturePayload({ ...state, isForMinor: false }, { ...consent, asksSelfie: false }, { linkId: LINK, localeId: 'en', now: NOW });
    expect(adult).not.toHaveProperty('guardian');
    expect(adult).not.toHaveProperty('selfieJpeg');
    expect(() => buildConsentSignaturePayload(EMPTY_CONSENT, consent, { linkId: LINK, localeId: 'en', now: NOW })).toThrow();
  });

  it('a consent her booking asks for (G7, D200) carries the booking id instead of a link id', () => {
    const state = { agreed: true, agreedAt: NOW, signedName: 'Ana Souza', isForMinor: false, signaturePng: 'iVBO' };
    const payload = buildConsentSignaturePayload(state, { ...consent, asksSelfie: false }, { bookingId: 'bk-1', localeId: 'en', now: NOW });
    expect(payload).toMatchObject({ schema: 1, bookingId: 'bk-1', consentID: consent.consentID });
    expect(payload).not.toHaveProperty('linkId');
  });
});

describe('the consent in the health form context (G7, D200)', () => {
  const wire = { bookingId: 'b1', professional: { displayName: 'Maria' }, formVersion: 2, template: { questions: [] }, inboxKey: { keyId: 'k', alg: 'hpke-v1', pub: 'p' }, intakeCompletedWithinMonths: false };

  it('reads her consent when the server sends it, and leaves out one it cannot read', () => {
    expect(parseWireFormContext({ ...wire, consent }).consent).toEqual(consent);
    expect(parseWireFormContext(wire).consent).toBeUndefined();
    expect(parseWireFormContext({ ...wire, consent: { ...consent, textHash: 'nope' } }).consent).toBeUndefined();
    expect(parseWireFormContext({ ...wire, consent: { ...consent, textHash: 'nope' } }).bookingId).toBe('b1');
  });
});
