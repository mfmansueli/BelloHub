// FORMS-B, a form link (`/f/{token}`): the route, the wire, and the pure rules of her own form (Cl-10): steps,
// what blocks "Continue", numbers in the page language, the minutes the intro promises, and the sealed `form`
// payload, which carries answers only (no points, values or results), and a health form with no booking behind it.

import { describe, expect, it } from 'vitest';

import { createApi } from '../../src/api/client';
import { ApiError, codeForServer } from '../../src/api/errors';
import { NO_OPTION_ID, YES_OPTION_ID, parsePublicForm } from '../../src/api/parse';
import type { FormLinkContext, PublicForm, PublicFormQuestion, WireProfile } from '../../src/api/types';
import { parseRoute, routePath } from '../../src/app/router';
import { PAYLOAD_LIMITS } from '../../src/crypto/envelope';
import { framePlaintext } from '../../src/crypto/seal';
import { sealAndSend } from '../../src/crypto/submit';
import {
  FIRST,
  answerOf,
  buildFormPayload,
  firstProblem,
  fixedAnswer,
  hasReview,
  minutesFor,
  nextStep,
  partOf,
  partsOf,
  previousStep,
  sameStep,
  sendsHere,
  problemOf,
  readNumber,
  textLimit,
  toggleOption,
} from '../../src/routes/form/customForm';
import { EMPTY_INTAKE, buildIntakePayload, healthFormContext } from '../../src/routes/form/payload';

function makeQuestion(kind: PublicFormQuestion['kind'], extra: Partial<PublicFormQuestion> = {}): PublicFormQuestion {
  const options =
    kind === 'yesNo'
      ? [{ id: YES_OPTION_ID, text: '' }, { id: NO_OPTION_ID, text: '' }]
      : kind === 'single' || kind === 'multiple'
        ? [{ id: 'a', text: 'A' }, { id: 'b', text: 'B' }, { id: 'c', text: 'C' }]
        : [];
  return { id: `q-${kind}`, text: `A ${kind} question`, kind, isRequired: false, options, ...extra };
}

/** One of her headings: level 1 starts a part, level 2 only labels the questions under it. */
function section(text: string, level = 1): PublicFormQuestion {
  return { id: `s-${text}`, text, kind: 'section', isRequired: false, options: [], section: { level } };
}

function makeForm(questions: PublicFormQuestion[] = [makeQuestion('single', { isRequired: true }), makeQuestion('multiple'), makeQuestion('yesNo', { isRequired: true }), makeQuestion('number'), makeQuestion('text')]): PublicForm {
  return { formID: 'form-1', version: 4, title: 'Follow-up', details: 'Two minutes.', questions };
}

function makeProfile(): WireProfile {
  return {
    schemaVersion: 1,
    slug: 'maria',
    displayName: 'Maria Beauty',
    regionCode: 'BR',
    timeZoneID: 'America/Sao_Paulo',
    currencyCode: 'BRL',
    locales: ['pt-BR', 'en'],
    credentials: [],
    services: [],
    addOns: [],
    booking: { acceptingBookings: true, requiresApproval: false, maxGuests: 0, maxDaysAhead: 60 },
    policy: { freeWindowHours: 24, clientCanReschedule: true, afterWindowCancel: 'allow', afterWindowReschedule: 'request', askConfirmation: true, graceMinutes: 15 },
    rulesText: {},
    inboxKey: { keyId: 'page-key', alg: 'hpke-v1', pub: 'p' },
    updatedAt: '2026-10-01T00:00:00.000Z',
  };
}

describe('the form link route', () => {
  it('opens /f/<token> and nothing longer or shorter', () => {
    const token = 'AbCdEfGhIjKlMnOpQrStUv';
    expect(parseRoute(`/f/${token}`)).toEqual({ kind: 'formLink', token });
    expect(routePath({ kind: 'formLink', token })).toBe(`/f/${token}`);
    expect(parseRoute(`/f/${token}/more`)).toEqual({ kind: 'notFound' });
    expect(parseRoute('/f/short')).toEqual({ kind: 'notFound' });
    expect(parseRoute('/f')).toEqual({ kind: 'notFound' });
  });

  it('maps the link codes of the server: expired, cancelled, one answer per link, a kind that does not match', () => {
    expect(codeForServer('LINK_EXPIRED')).toBe('expired');
    expect(codeForServer('LINK_CANCELLED')).toBe('cancelled');
    expect(codeForServer('ALREADY_ANSWERED')).toBe('alreadyAnswered');
    expect(codeForServer('KIND_MISMATCH')).toBe('invalidInput');
  });
});

describe('the published form (parsePublicForm)', () => {
  it('keeps the questions the page can show and gives yes/no its two fixed ids', () => {
    const form = parsePublicForm({
      formID: 'f', version: 2, title: 'T', details: 'D',
      questions: [
        { id: 'q1', text: 'Feel?', kind: 'single', isRequired: true, options: [{ id: 'o1', text: 'Fine' }, { id: 'o2', text: '' }] },
        { id: 'q2', text: 'Sting?', kind: 'yesNo', isRequired: false, options: [{ id: YES_OPTION_ID.toLowerCase(), text: '' }] },
        { id: 'q3', text: 'Future kind', kind: 'slider', isRequired: true, options: [] },
        { id: 'q4', text: 'No options', kind: 'multiple', isRequired: false, options: [] },
        { id: 'q5', text: '  ', kind: 'text', isRequired: false, options: [] },
      ],
    });
    expect(form.questions.map((question) => question.id)).toEqual(['q1', 'q2']);
    expect(form.questions[0]?.options).toEqual([{ id: 'o1', text: 'Fine' }]);
    expect(form.questions[1]?.options).toEqual([{ id: YES_OPTION_ID.toLowerCase(), text: '' }, { id: NO_OPTION_ID, text: '' }]);
  });

  it('refuses a form without its identity', () => {
    expect(() => parsePublicForm({ version: 1, title: 'T', questions: [] })).toThrow(ApiError);
  });
});

describe('the client: getFormLinkContext and a sealed answer through a link', () => {
  it('composes the link with her public page and sends link: form only for a form link', async () => {
    const calls: { name: string; data: unknown }[] = [];
    const api = createApi({
      call: (name, data) => {
        calls.push({ name, data });
        switch (name) {
          case 'getPublicPage':
            return Promise.resolve({ profile: makeProfile(), intakeAvailable: true, features: { whatsAppAutomation: false, smsCallingCodes: [] }, serverTime: 'x' });
          case 'getFormLinkContext':
            return Promise.resolve({
              linkId: 'link-1', slug: 'maria', professional: { displayName: 'Maria Beauty' }, inboxKey: { keyId: 'link-key', alg: 'hpke-v1', pub: 'q' },
              expiresAt: '2026-12-30T00:00:00.000Z', answered: false, content: { kind: 'custom', form: makeForm() },
            });
          case 'submitSealed':
            return Promise.resolve({ ok: true });
          default:
            return Promise.reject(new Error(name));
        }
      },
    });
    const link = await api.getFormLinkContext('T');
    expect(link.linkId).toBe('link-1');
    expect(link.professional.firstName).toBe('Maria');
    expect(link.professional.locales).toEqual(['pt-BR', 'en']);
    expect(link.inboxKey.keyId).toBe('link-key');
    expect(link.content.kind).toBe('custom');
    const envelope = { v: 1, suite: 'hpke-x25519-hkdf-sha256-chacha20poly1305', keyId: 'k', kind: 'form', itemId: 'i', enc: 'e', ct: 'c' } as const;
    await api.submitSealed('T', envelope, 'form');
    await api.submitSealed('B', { ...envelope, kind: 'intake' });
    const sent = calls.filter((call) => call.name === 'submitSealed').map((call) => Object.keys(call.data as object).sort());
    expect(sent).toEqual([['envelope', 'link', 'token'], ['envelope', 'token']]);
  });

  it('says update only on a returning client health link (W9, D253 option 3)', async () => {
    const answer = (update: boolean) =>
      createApi({
        call: (name) => {
          if (name === 'getPublicPage') {
            return Promise.resolve({ profile: makeProfile(), intakeAvailable: true, features: { whatsAppAutomation: false, smsCallingCodes: [] }, serverTime: 'x' });
          }
          return Promise.resolve({
            linkId: 'link-1', slug: 'maria', professional: { displayName: 'Maria Beauty' }, inboxKey: { keyId: 'k', alg: 'hpke-v1', pub: 'q' },
            expiresAt: '2026-12-30T00:00:00.000Z', answered: false,
            content: { kind: 'health', formVersion: 2, template: { questions: [] }, ...(update ? { update: true } : {}) },
          });
        },
      }).getFormLinkContext('T');
    const returning = await answer(true);
    const first = await answer(false);
    expect(returning.content.kind === 'health' && returning.content.update).toBe(true);
    expect(first.content.kind === 'health' && first.content.update).toBeUndefined();
  });

  it('sealAndSend passes the link on to every send', async () => {
    const links: unknown[] = [];
    const key = { keyId: 'k', alg: 'hpke-v1' as const, pub: 'p' };
    await sealAndSend(
      { token: 'T', link: 'form', kind: 'form', payload: () => ({}), inboxKey: key, sealed: null, freshKey: () => Promise.resolve(key), keep: () => undefined },
      {
        seal: (request) => Promise.resolve({ v: 1, suite: 'hpke-x25519-hkdf-sha256-chacha20poly1305', keyId: request.inboxKey.keyId, kind: request.kind, itemId: 'i', enc: 'e', ct: 'c' }),
        send: (_token, _envelope, link) => {
          links.push(link);
          return Promise.resolve();
        },
      },
    );
    expect(links).toEqual(['form']);
  });
});

describe('her own form: steps', () => {
  it('starts on the first question (D224, W1: no intro), goes through each, then the review; back walks the same way', () => {
    expect(FIRST).toEqual({ kind: 'question', index: 0 });
    expect(nextStep({ kind: 'question', index: 0 }, 2)).toEqual({ kind: 'question', index: 1 });
    expect(nextStep({ kind: 'question', index: 1 }, 2)).toEqual({ kind: 'review' });
    expect(nextStep({ kind: 'review' }, 2)).toEqual({ kind: 'review' });
    expect(previousStep({ kind: 'review' }, 2)).toEqual({ kind: 'question', index: 1 });
    expect(previousStep({ kind: 'question', index: 1 }, 2)).toEqual({ kind: 'question', index: 0 });
    // The first question has nothing before it: the browser's Back leaves the page (and asks when something is written).
    expect(previousStep({ kind: 'question', index: 0 }, 2)).toEqual({ kind: 'question', index: 0 });
    // The signature's own screen goes back to its question.
    expect(previousStep({ kind: 'sign', index: 1 }, 2)).toEqual({ kind: 'question', index: 1 });
    expect(sameStep({ kind: 'sign', index: 1 }, { kind: 'question', index: 1 })).toBe(false);
    expect(sameStep({ kind: 'sign', index: 1 }, { kind: 'sign', index: 1 })).toBe(true);
  });

  it('an answer changed from the review goes back to the review', () => {
    expect(nextStep({ kind: 'question', index: 0 }, 5, true)).toEqual({ kind: 'review' });
  });

  it('a form of one part sends from its last question; a form of more parts has the review (W6a)', () => {
    const plain = makeForm([makeQuestion('text'), makeQuestion('single')]);
    expect(hasReview(plain)).toBe(false);
    expect(sendsHere({ kind: 'question', index: 1 }, 2, false)).toBe(true);
    expect(sendsHere({ kind: 'question', index: 0 }, 2, false)).toBe(false);
    expect(sendsHere({ kind: 'question', index: 1 }, 2, true)).toBe(false);
    const sections = makeForm([section('Your skin'), makeQuestion('text', { id: 'a' }), section('Habits'), makeQuestion('single', { id: 'b' })]);
    expect(hasReview(sections)).toBe(true);
  });
});

describe('her own form: parts (W2a)', () => {
  it('each top-level heading starts a part; questions before the first heading make one; subheadings do not', () => {
    const form = makeForm([
      makeQuestion('text', { id: 'a' }),
      section('Your skin'),
      makeQuestion('single', { id: 'b' }),
      section('Morning', 2),
      makeQuestion('yesNo', { id: 'c' }),
      section('Empty part'),
      section('Habits'),
      makeQuestion('number', { id: 'd' }),
    ]);
    expect(partsOf(form)).toEqual([{ indexes: [0] }, { title: 'Your skin', indexes: [1, 2] }, { title: 'Habits', indexes: [3] }]);
    expect(partOf(partsOf(form), 2)).toEqual({ number: 2, total: 3, title: 'Your skin' });
    expect(partOf(partsOf(form), 0)).toEqual({ number: 1, total: 3 });
  });

  it('a form of one part shows no part label', () => {
    const form = makeForm([section('Only'), makeQuestion('text', { id: 'a' })]);
    expect(partsOf(form)).toHaveLength(1);
    expect(partOf(partsOf(form), 0)).toBeNull();
    expect(hasReview(form)).toBe(false);
  });
});

describe('her own form: what blocks "Continue"', () => {
  it('a required question needs an answer; an optional one does not', () => {
    expect(problemOf(makeQuestion('single', { isRequired: true }), undefined, 'en')).toBe('required');
    expect(problemOf(makeQuestion('single', { isRequired: true }), ['a'], 'en')).toBeNull();
    expect(problemOf(makeQuestion('text', { isRequired: true }), '   ', 'en')).toBe('required');
    expect(problemOf(makeQuestion('text'), '', 'en')).toBeNull();
    expect(problemOf(makeQuestion('multiple', { isRequired: true }), [], 'en')).toBe('required');
  });

  it('a typed number must read as a number, even on an optional question', () => {
    expect(problemOf(makeQuestion('number'), 'abc', 'en')).toBe('number');
    expect(problemOf(makeQuestion('number'), '', 'en')).toBeNull();
    expect(problemOf(makeQuestion('number', { isRequired: true }), '', 'en')).toBe('required');
    expect(problemOf(makeQuestion('number', { isRequired: true }), '2,5', 'pt-BR')).toBeNull();
  });

  it('finds the first question that still blocks the send', () => {
    const form = makeForm();
    expect(firstProblem(form, {}, 'en')).toBe(0);
    expect(firstProblem(form, { 'q-single': ['a'] }, 'en')).toBe(2);
    expect(firstProblem(form, { 'q-single': ['a'], 'q-yesNo': [NO_OPTION_ID] }, 'en')).toBeNull();
  });
});

describe('her own form: numbers in the page language', () => {
  it.each([
    ['3.5', 'en', 3.5],
    ['3,5', 'pt-BR', 3.5],
    ['3.5', 'pt-BR', 3.5],
    ['1.500', 'pt-BR', 1500],
    ['1.500', 'en', 1.5],
    ['1,500', 'en', 1500],
    ['1.234,5', 'de', 1234.5],
    ['1,234.5', 'en', 1234.5],
    ['12', 'fr', 12],
    ['1 234,5', 'fr', 1234.5],
    ['٣٫٥', 'ar', 3.5],
    ['١٢', 'ar', 12],
    ['-2', 'en', -2],
    ['\u{2212}2', 'en', -2],
    ['.5', 'en', 0.5],
    ['७', 'hi', 7],
  ])('%s in %s is %d', (raw, locale, value) => {
    expect(readNumber(raw, locale)).toBe(value);
  });

  it.each(['', 'abc', '3..5', '1.2.3', '1,2,3', '3,5.2,1', '--3', '3-'])('%s is not a number', (raw) => {
    expect(readNumber(raw, 'en')).toBeNull();
  });
});

describe('her own form: answers and the sealed payload', () => {
  it('single and yes/no keep one option; multiple toggles; ids the question does not offer are dropped', () => {
    const multiple = makeQuestion('multiple');
    expect(toggleOption(makeQuestion('single'), ['a'], 'b')).toEqual(['b']);
    expect(toggleOption(multiple, ['a'], 'b')).toEqual(['a', 'b']);
    expect(toggleOption(multiple, ['a', 'b'], 'a')).toEqual(['b']);
    expect(answerOf(multiple, ['c', 'zzz', 'a'], 'en')).toEqual({ choices: ['a', 'c'] });
    expect(answerOf(makeQuestion('yesNo'), [YES_OPTION_ID], 'en')).toEqual({ choices: [YES_OPTION_ID] });
    expect(answerOf(makeQuestion('single'), ['zzz'], 'en')).toBeNull();
  });

  it('knows the fixed yes/no ids in either case', () => {
    expect(fixedAnswer(YES_OPTION_ID.toLowerCase())).toBe('yes');
    expect(fixedAnswer(NO_OPTION_ID)).toBe('no');
    expect(fixedAnswer('a')).toBeNull();
  });

  it('carries the link, the form version and only the answered questions, in the form order, and no points or results', () => {
    const now = new Date('2026-11-30T12:00:00.000Z');
    const payload = buildFormPayload(
      makeForm(),
      { 'q-text': '  Started a vitamin C serum  ', 'q-single': ['b'], 'q-yesNo': [NO_OPTION_ID], 'q-number': '2,5', 'q-multiple': [] },
      { linkId: 'link-1', localeId: 'pt-BR', now },
    );
    expect(payload).toEqual({
      schema: 1,
      linkId: 'link-1',
      formID: 'form-1',
      version: 4,
      localeId: 'pt-BR',
      answers: [
        { questionID: 'q-single', value: { choices: ['b'] } },
        { questionID: 'q-yesNo', value: { choices: [NO_OPTION_ID] } },
        { questionID: 'q-number', value: { number: 2.5 } },
        { questionID: 'q-text', value: { text: 'Started a vitamin C serum' } },
      ],
      submittedAt: now.toISOString(),
    });
    expect(JSON.stringify(payload)).not.toMatch(/points|values|score|result/i);
  });

  it('caps a text answer so every text question full still seals under the form envelope cap', () => {
    expect(textLimit(makeForm())).toBe(1000);
    for (const count of [1, 5, 17, 50]) {
      const questions = Array.from({ length: count }, (_, index) => makeQuestion('text', { id: `6f1c2d3e-4b5a-4c6d-8e7f-${String(index).padStart(12, '0')}` }));
      const form = makeForm(questions);
      // Devanagari: three UTF-8 bytes a letter, the costliest a text box can take.
      const drafts = Object.fromEntries(questions.map((question) => [question.id, 'क'.repeat(textLimit(form))]));
      const payload = buildFormPayload(form, drafts, { linkId: '6f1c2d3e-4b5a-4c6d-8e7f-90a1b2c3d4e5', localeId: 'hi', now: new Date(0) });
      expect(framePlaintext({ kind: 'form', payload, inboxKey: { keyId: 'k', alg: 'hpke-v1', pub: 'p' } }).length, `${String(count)} text questions`).toBeLessThanOrEqual(PAYLOAD_LIMITS.form);
    }
  });
});

describe('her own form: the intro', () => {
  it('promises whole minutes, at least one', () => {
    expect(minutesFor(makeForm([]))).toBe(1);
    expect(minutesFor(makeForm([makeQuestion('yesNo')]))).toBe(1);
    expect(minutesFor(makeForm())).toBe(2);
    expect(minutesFor(makeForm(Array.from({ length: 6 }, () => makeQuestion('text'))))).toBe(5);
  });
});

describe('the health form through a form link', () => {
  const link: FormLinkContext = {
    linkId: 'link-9',
    professional: { slug: 'maria', displayName: 'Maria Beauty', firstName: 'Maria', locales: ['en'], defaultLocale: 'en', regionCode: 'BR', timeZoneID: 'UTC', currencyCode: 'BRL' },
    inboxKey: { keyId: 'k', alg: 'hpke-v1', pub: 'p' },
    expiresAt: '2026-12-30T00:00:00.000Z',
    answered: false,
    content: { kind: 'health', formVersion: '3', questions: [{ key: 'allergies', kind: 'yesNo', label: { en: 'Allergies?' }, required: true }] },
  };

  it('has no booking, no "sent this year" and no check-in behind it', () => {
    const context = healthFormContext(link, '3', link.content.kind === 'health' ? link.content.questions : []);
    expect(context.bookingId).toBe('');
    expect(context.intake).toMatchObject({ available: true, completedWithin12Months: false, formVersion: '3' });
    expect(context.checkIn.available).toBe(false);
  });

  it('seals the intake payload with an empty booking id and the link id', () => {
    const context = healthFormContext(link, '3', link.content.kind === 'health' ? link.content.questions : []);
    const now = new Date('2026-11-30T12:00:00.000Z');
    const payload = buildIntakePayload({ ...EMPTY_INTAKE, answers: { allergies: false } }, { context, localeId: 'en', now, linkId: 'link-9' });
    expect(payload).toEqual({ schema: 2, bookingId: '', linkId: 'link-9', localeId: 'en', formVersion: '3', answers: { allergies: false }, isForMinor: false, submittedAt: now.toISOString() });
  });
});
