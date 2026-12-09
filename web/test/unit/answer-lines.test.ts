// The answers as words (routes/form/answerLines.ts), kept on the screen when the link ends.

import { describe, expect, it } from 'vitest';

import { YES_OPTION_ID } from '../../src/api/parse';
import type { FormQuestion, PublicForm } from '../../src/api/types';
import { makeTranslate } from '../../src/i18n';
import en from '../../src/i18n/en.json';
import { customLines, intakeLines } from '../../src/routes/form/answerLines';
import { hasDrafts, sameStep } from '../../src/routes/form/customForm';
import { EMPTY_INTAKE, hasIntakeAnswers } from '../../src/routes/form/payload';

const t = makeTranslate(en, 'en');

const form: PublicForm = {
  formID: 'f',
  version: 1,
  title: 'T',
  details: '',
  questions: [
    { id: 'm', text: 'Where?', kind: 'multiple', isRequired: false, options: [{ id: 'a', text: 'Face' }, { id: 'b', text: 'Neck' }] },
    { id: 'y', text: 'Yes?', kind: 'yesNo', isRequired: false, options: [{ id: YES_OPTION_ID, text: '' }] },
    { id: 'n', text: 'How many?', kind: 'number', isRequired: false, options: [] },
    { id: 't', text: 'More?', kind: 'text', isRequired: false, options: [] },
  ],
};

const questions: FormQuestion[] = [
  { key: 'q1', kind: 'multiChoice', label: { 'pt-BR': 'Alergias?' }, options: [{ value: 'latex', label: { en: 'Latex' } }, { value: 'nuts', label: { en: 'Nuts' } }] },
  { key: 'q2', kind: 'yesNo', label: { en: 'Medicine?' } },
  { key: 'q3', kind: 'text', label: { en: 'More?' } },
  { key: 'adult', kind: 'yesNo', label: { en: 'Adult?' }, audience: 'adult' },
] as FormQuestion[];

describe('customLines', () => {
  it('lists what is written, in order, and leaves blanks out', () => {
    const lines = customLines(t, 'en', form, { m: ['b', 'a'], y: [YES_OPTION_ID], n: '2.5', t: '  ' });
    expect(lines.map((line) => line.answer)).toEqual(['Face, Neck', 'Yes', '2.5']);
    expect(lines[0]?.question).toBe('Where?');
  });

  it('keeps a number it cannot read as typed, and knows no language for her words', () => {
    const [line] = customLines(t, 'en', form, { n: 'two' });
    expect(line?.answer).toBe('two');
    expect(line?.lang).toBeUndefined();
  });
});

describe('intakeLines', () => {
  it('uses the option labels and the known language of a question', () => {
    const state = { ...EMPTY_INTAKE, answers: { q1: ['latex', 'nuts'], q2: false, q3: ' note ' } };
    expect(intakeLines(t, 'en', 'en', questions, state)).toEqual([
      { key: 'q1', question: 'Alergias?', lang: 'pt-BR', answer: 'Latex, Nuts' },
      { key: 'q2', question: 'Medicine?', lang: undefined, answer: 'No' },
      { key: 'q3', question: 'More?', lang: undefined, answer: 'note' },
    ]);
  });

  it('keeps the details written under a yes in the copy (12.2, D198)', () => {
    const asks: FormQuestion[] = [{ key: 'own.k', kind: 'yesNo', label: { en: 'Keloid?' }, asksDetails: true }];
    const lines = intakeLines(t, 'en', 'en', asks, { ...EMPTY_INTAKE, answers: { 'own.k': true }, details: { 'own.k': ' Twice ' } });
    expect(lines.map((line) => line.answer)).toEqual(['Yes · Twice']);
  });

  it('lists the young person and leaves out the adult questions', () => {
    const lines = intakeLines(t, 'en', 'en', questions, { answers: { adult: true }, details: {}, isForMinor: true, minorName: ' Bia ' });
    expect(lines.map((line) => line.answer)).toEqual(['Bia']);
  });
});

describe('what counts as written', () => {
  it('text, a choice or a No; never spaces or an emptied choice', () => {
    expect(hasDrafts({})).toBe(false);
    expect(hasDrafts({ a: ' ', b: [] })).toBe(false);
    expect(hasDrafts({ a: 'x' })).toBe(true);
    expect(hasDrafts({ b: ['1'] })).toBe(true);
    expect(hasIntakeAnswers(EMPTY_INTAKE)).toBe(false);
    expect(hasIntakeAnswers({ ...EMPTY_INTAKE, answers: { a: false } })).toBe(true);
    expect(hasIntakeAnswers({ ...EMPTY_INTAKE, minorName: 'Bia' })).toBe(true);
  });

  it('two steps are the same by kind and question', () => {
    expect(sameStep({ kind: 'question', index: 1 }, { kind: 'question', index: 1 })).toBe(true);
    expect(sameStep({ kind: 'question', index: 1 }, { kind: 'question', index: 2 })).toBe(false);
    expect(sameStep({ kind: 'question', index: 0 }, { kind: 'review' })).toBe(false);
  });
});
