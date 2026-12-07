import { describe, expect, it } from 'vitest';

import { FORM, REQUEST, SIZE } from '../../src/config/limits.js';
import { PublicFormSchema, requestSlots } from '../../src/contracts/forms.js';

// Form import fidelity (docs/plans/form-import-fidelity-2026-12.md): sections, signatures, text inputs, details and
// photo labels in a published form, and caps a real anamnesis fits in (C9) while a link document stays well under
// Firestore's 1 MiB. The app's `CustomFormRules` and the page's `customForm.ts` hold the same numbers.

const FORM_ID = '6A1B2C3D-4E5F-4A6B-8C7D-8E9F0A1B2C3D';
const YES = 'F0F00000-0000-4000-8000-000000000001';
const NO = 'F0F00000-0000-4000-8000-000000000002';

let counter = 0;
const nextId = (): string => {
  counter += 1;
  return `A0000000-0000-4000-8000-${counter.toString(16).padStart(12, '0')}`;
};

const question = (overrides: Record<string, unknown> = {}) => ({
  id: nextId(),
  text: 'How does your skin feel after washing?',
  kind: 'text',
  isRequired: false,
  options: [],
  ...overrides
});
const section = (title: string, level: 1 | 2 = 1) => question({ text: title, kind: 'section', section: { level } });
const choice = (kind: 'single' | 'multiple', count: number, overrides: Record<string, unknown> = {}) =>
  question({ kind, options: Array.from({ length: count }, (_, index) => ({ id: nextId(), text: `Option ${String(index + 1)}` })), ...overrides });

function makeForm(questions: unknown[], overrides: Record<string, unknown> = {}) {
  return { formID: FORM_ID, version: 1, title: 'Acne assessment', details: '', questions, ...overrides };
}

describe('sections, signatures and answer styles (C1, C3, C5)', () => {
  it('accepts sections and subsections, which are never required and never count as questions', () => {
    const form = makeForm([section('A. History'), question(), section('Morning and night routine', 2), question()]);
    const parsed = PublicFormSchema.parse(form);
    expect(parsed.questions.map((item) => item.section?.level)).toEqual([1, undefined, 2, undefined]);
    expect(PublicFormSchema.safeParse(makeForm([section('A. History')])).success).toBe(false);
    expect(PublicFormSchema.safeParse(makeForm([{ ...section('A'), isRequired: true }, question()])).success).toBe(false);
    expect(PublicFormSchema.safeParse(makeForm([question({ section: { level: 1 } })])).success).toBe(false);
    expect(PublicFormSchema.safeParse(makeForm([section('A', 3 as 1), question()])).success).toBe(false);
  });

  it('takes the words of a signature step up to its own cap, every other kind up to the question cap', () => {
    const declaration = 'I declare that the information above is true. '.repeat(60).slice(0, FORM.signatureTextChars);
    expect(PublicFormSchema.safeParse(makeForm([question({ kind: 'signature', isRequired: true, text: declaration })])).success).toBe(true);
    expect(PublicFormSchema.safeParse(makeForm([question({ text: 'x'.repeat(FORM.questionChars) })])).success).toBe(true);
    expect(PublicFormSchema.safeParse(makeForm([question({ text: 'x'.repeat(FORM.questionChars + 1) })])).success).toBe(false);
    const signatures = Array.from({ length: FORM.signatures + 1 }, () => question({ kind: 'signature', text: 'I agree.' }));
    expect(PublicFormSchema.safeParse(makeForm(signatures)).success).toBe(false);
  });

  it('carries the input style only on a text question and details only on a choice', () => {
    for (const input of ['long', 'date', 'phone', 'email']) {
      expect(PublicFormSchema.safeParse(makeForm([question({ input })])).success).toBe(true);
    }
    expect(PublicFormSchema.safeParse(makeForm([question({ input: 'color' })])).success).toBe(false);
    expect(PublicFormSchema.safeParse(makeForm([question({ kind: 'number', input: 'long' })])).success).toBe(false);
    expect(PublicFormSchema.safeParse(makeForm([choice('single', 3, { asksDetails: true })])).success).toBe(true);
    const yesNo = question({ kind: 'yesNo', options: [{ id: YES, text: '' }, { id: NO, text: '' }], asksDetails: true });
    expect(PublicFormSchema.safeParse(makeForm([yesNo])).success).toBe(true);
    expect(PublicFormSchema.safeParse(makeForm([question({ asksDetails: true })])).success).toBe(false);
  });
});

describe('photo requests with labels (C4)', () => {
  const photo = (count: number, labels?: string[]) =>
    question({ kind: 'photo', isRequired: true, photo: { purpose: 'before', count, showsTips: true, ...(labels ? { labels } : {}) } });

  it('asks up to six photos, each with at most one label', () => {
    const form = PublicFormSchema.parse(makeForm([photo(3, ['Front', 'Left side', 'Right side']), photo(REQUEST.photoCount)]));
    expect(form.questions[0]?.photo?.labels).toEqual(['Front', 'Left side', 'Right side']);
    expect(requestSlots(form)).toEqual({ photos: 3 + REQUEST.photoCount, files: 0 });
    expect(PublicFormSchema.safeParse(makeForm([photo(REQUEST.photoCount + 1)])).success).toBe(false);
    expect(PublicFormSchema.safeParse(makeForm([photo(1, ['Front', 'Back'])])).success).toBe(false);
    expect(PublicFormSchema.safeParse(makeForm([photo(1, ['x'.repeat(REQUEST.photoLabelChars + 1)])])).success).toBe(false);
  });

  it('allows twenty photos and files in one form, no more', () => {
    const many = Array.from({ length: REQUEST.itemsPerForm / 4 }, () => photo(4));
    expect(PublicFormSchema.safeParse(makeForm(many)).success).toBe(true);
    expect(PublicFormSchema.safeParse(makeForm([...many, photo(1)])).success).toBe(false);
  });
});

describe('a real anamnesis fits (C9)', () => {
  it('takes 150 questions of 500 characters in 60 sections, and refuses the 151st', () => {
    const questions: unknown[] = [];
    for (let index = 0; index < FORM.questions; index += 1) {
      if (index % 3 === 0 && questions.length < FORM.questions + FORM.sections) questions.push(section(`Section ${String(index)}`));
      questions.push(question({ text: 'q'.repeat(FORM.questionChars) }));
    }
    expect(PublicFormSchema.safeParse(makeForm(questions)).success).toBe(true);
    expect(PublicFormSchema.safeParse(makeForm([...questions, question()])).success).toBe(false);
  });

  it('keeps a maximal link document well under 1 MiB, in any alphabet', () => {
    // Every cap at once, in four-byte characters where the caps count UTF-16 units (an emoji is two), and the byte cap
    // of the whole form, which is what actually bounds it.
    const wide = (chars: number) => '\u{1F600}'.repeat(Math.floor(chars / 2));
    const questions = Array.from({ length: FORM.questions }, () =>
      choice('multiple', FORM.options, { text: wide(FORM.questionChars), asksDetails: true })
    ).map((item) => ({ ...item, options: item.options.map((option: { id: string }) => ({ ...option, text: wide(FORM.optionChars) })) }));
    const huge = makeForm(questions, { title: wide(FORM.titleChars), details: wide(FORM.detailsChars) });
    expect(Buffer.byteLength(JSON.stringify(huge), 'utf8')).toBeGreaterThan(FORM.wireBytes);
    expect(PublicFormSchema.safeParse(huge).success).toBe(false);
    // A link document is the form plus a few small fields (ids, hashes, dates, slots, items): a 4 KiB allowance.
    expect(FORM.wireBytes + 4 * 1024).toBeLessThan(0.6 * 1024 * 1024);
  });

  it('seals the answers of a full form inline, never past the inline cap', () => {
    expect(SIZE.formBytes + SIZE.envelopeSlackBytes).toBeLessThan(SIZE.inlineBytes);
    expect(SIZE.formBytes).toBeGreaterThanOrEqual(192 * 1024);
  });
});
