// Cl-10, her own form through a form link (FORMS-B, forms-link-contract.md): the rules, pure. Which step shows, what a
// question still needs, how a typed number is read in the page language, the minutes the intro promises, and the
// `form` payload that gets sealed. Nothing here stores or sends anything; the answers live only in the component.
// The published form carries no points, values or results, so nothing here can score an answer, and nothing does.

import { NO_OPTION_ID, YES_OPTION_ID } from '../../api/parse';
import type { PublicForm, PublicFormQuestion } from '../../api/types';
import type { FormAnswer, FormAnswerValue, FormAnswersPayload } from '../../crypto/envelope';
import { toAsciiDigits } from '../../lib/digits';

/** What is on the screen for each question, by question id: the words or number as typed, or the chosen option ids. */
export type Drafts = Readonly<Record<string, string | readonly string[]>>;

export type Step = { readonly kind: 'intro' } | { readonly kind: 'question'; readonly index: number } | { readonly kind: 'review' };

export const INTRO: Step = { kind: 'intro' };

export function sameStep(a: Step, b: Step): boolean {
  return a.kind === 'question' && b.kind === 'question' ? a.index === b.index : a.kind === b.kind;
}

/** Something is written or chosen that leaving the page would lose. */
export function hasDrafts(drafts: Drafts): boolean {
  return Object.values(drafts).some((draft) => (typeof draft === 'string' ? draft.trim() !== '' : draft.length > 0));
}

/** Why "Continue" does not move on: a required question left blank, or a number the page cannot read. */
export type Problem = 'required' | 'number';

export function isChoice(question: PublicFormQuestion): boolean {
  return question.kind === 'single' || question.kind === 'multiple' || question.kind === 'yesNo';
}

/** The yes/no option a fixed id stands for (the ids may arrive in either case). */
export function fixedAnswer(id: string): 'yes' | 'no' | null {
  const upper = id.toUpperCase();
  return upper === YES_OPTION_ID ? 'yes' : upper === NO_OPTION_ID ? 'no' : null;
}

// MARK: - Steps

/** After "Continue": the next question, then the review. Coming from the review, back to it. */
export function nextStep(step: Step, total: number, returning = false): Step {
  if (step.kind === 'review') return step;
  if (returning && step.kind === 'question') return { kind: 'review' };
  const next = step.kind === 'intro' ? 0 : step.index + 1;
  return next < total ? { kind: 'question', index: next } : { kind: 'review' };
}

/** After "Back": the question before, the intro before the first, the last question before the review. */
export function previousStep(step: Step, total: number): Step {
  if (step.kind === 'intro') return step;
  if (step.kind === 'review') return total > 0 ? { kind: 'question', index: total - 1 } : INTRO;
  return step.index > 0 ? { kind: 'question', index: step.index - 1 } : INTRO;
}

// MARK: - Numbers

/** The page language's grouping and decimal marks, in ASCII (Arabic's thousands and decimal marks read as , and .). */
export function separatorsOf(locale: string): { readonly group: string; readonly decimal: string } {
  const parts = new Intl.NumberFormat(locale).formatToParts(11111.5);
  const mark = (type: string, fallback: string): string => toAsciiDigits(parts.find((part) => part.type === type)?.value ?? fallback);
  return { group: mark('group', ','), decimal: mark('decimal', '.') };
}

/**
 * A number as she typed it, in any digits (Arabic-Indic, Devanagari, fullwidth) and with her language's marks: "3,5"
 * in Portuguese and "3.5" in English are both 3.5. One mark followed by exactly three digits is read as grouping only
 * when it is the language's grouping mark ("1.500" is 1500 in Portuguese, 1.5 in English); with both marks the last
 * one is the decimal. Null when it is not a number.
 */
export function readNumber(raw: string, locale: string): number | null {
  const { group, decimal } = separatorsOf(locale);
  // Direction marks a keyboard or a paste can carry, spaces and apostrophes used as grouping, and the other minus signs.
  const text = toAsciiDigits(raw)
    .replace(/[\u{200e}\u{200f}\u{61c}]/gu, '')
    .replace(/[\s\u{a0}\u{202f}\u{2009}']/gu, '')
    .replace(/^[\u{2212}\u{2012}\u{2013}]/u, '-');
  if (!/^-?[\d.,]+$/.test(text)) return null;
  const negative = text.startsWith('-');
  const body = negative ? text.slice(1) : text;
  const dots = body.split('.').length - 1;
  const commas = body.split(',').length - 1;
  let plain: string;
  if (dots > 0 && commas > 0) {
    const last = Math.max(body.lastIndexOf('.'), body.lastIndexOf(','));
    const mark = body.charAt(last);
    if (body.indexOf(mark) !== last) return null;
    plain = `${body.slice(0, last).replace(/[.,]/g, '')}.${body.slice(last + 1)}`;
  } else if (dots + commas === 0) {
    plain = body;
  } else {
    const mark = dots > 0 ? '.' : ',';
    const pieces = body.split(mark);
    const head = pieces[0] ?? '';
    const grouped = head.length >= 1 && head.length <= 3 && pieces.slice(1).every((piece) => piece.length === 3);
    if (pieces.length > 2) {
      if (!grouped) return null;
      plain = pieces.join('');
    } else {
      plain = grouped && mark === group && mark !== decimal ? pieces.join('') : pieces.join('.');
    }
  }
  if (!/^(\d+(\.\d*)?|\.\d+)$/.test(plain)) return null;
  const value = Number(plain) * (negative ? -1 : 1);
  return Number.isFinite(value) ? value : null;
}

// MARK: - Answers

function typed(draft: string | readonly string[] | undefined): string {
  return typeof draft === 'string' ? draft : '';
}

function chosen(question: PublicFormQuestion, draft: string | readonly string[] | undefined): string[] {
  if (!Array.isArray(draft)) return [];
  const picked = draft as readonly string[];
  // Only ids the question offers, in the order she wrote them; one for single and yes/no.
  const ids = question.options.map((option) => option.id).filter((id) => picked.includes(id));
  return question.kind === 'multiple' ? ids : ids.slice(0, 1);
}

/** A tap on an option: single and yes/no keep the one chosen, multiple toggles it. */
export function toggleOption(question: PublicFormQuestion, draft: string | readonly string[] | undefined, id: string): string[] {
  const current = Array.isArray(draft) ? [...(draft as readonly string[])] : [];
  if (question.kind !== 'multiple') return [id];
  return current.includes(id) ? current.filter((item) => item !== id) : [...current, id];
}

/** The value that gets sealed for a question, or null when it is left blank (a blank question has no entry). */
export function answerOf(question: PublicFormQuestion, draft: string | readonly string[] | undefined, locale: string): FormAnswerValue | null {
  if (isChoice(question)) {
    const ids = chosen(question, draft);
    return ids.length === 0 ? null : { choices: ids };
  }
  const text = typed(draft).trim();
  if (text === '') return null;
  if (question.kind === 'number') {
    const value = readNumber(text, locale);
    return value === null ? null : { number: value };
  }
  return { text };
}

/** What stops "Continue" on this question, if anything. An optional number still has to be a number when typed. */
export function problemOf(question: PublicFormQuestion, draft: string | readonly string[] | undefined, locale: string): Problem | null {
  if (question.kind === 'number' && typed(draft).trim() !== '' && readNumber(typed(draft), locale) === null) return 'number';
  return question.isRequired && answerOf(question, draft, locale) === null ? 'required' : null;
}

/** The first question that still stops the send, so the review can take her straight to it. */
export function firstProblem(form: PublicForm, drafts: Drafts, locale: string): number | null {
  const index = form.questions.findIndex((question) => problemOf(question, drafts[question.id], locale) !== null);
  return index < 0 ? null : index;
}

export interface PayloadInput {
  readonly linkId: string;
  readonly localeId: string;
  readonly now: Date;
}

export function buildFormPayload(form: PublicForm, drafts: Drafts, input: PayloadInput): FormAnswersPayload {
  const answers: FormAnswer[] = [];
  for (const question of form.questions) {
    const value = answerOf(question, drafts[question.id], input.localeId);
    if (value !== null) answers.push({ questionID: question.id, value });
  }
  return {
    schema: 1,
    linkId: input.linkId,
    formID: form.formID,
    version: form.version,
    localeId: input.localeId,
    answers,
    submittedAt: input.now.toISOString(),
  };
}

// MARK: - Size

/** Room the answers' words may take in a `form` envelope, leaving the ids, the numbers and the padding their share. */
const TEXT_BUDGET_BYTES = 48 * 1024;
/** The most a UTF-16 unit costs in UTF-8 (a Devanagari or CJK letter); an emoji is 4 bytes for 2 units. */
const BYTES_PER_UNIT = 3;

/**
 * The longest answer a text question takes: 1000 characters, less when her form has so many text questions that all of
 * them full could not be sealed (64 KiB, contract section 3). The page stops the typing instead of failing the seal.
 */
export function textLimit(form: PublicForm): number {
  const texts = form.questions.filter((question) => question.kind === 'text').length;
  return Math.min(1000, Math.floor(TEXT_BUDGET_BYTES / BYTES_PER_UNIT / Math.max(1, texts)));
}

// MARK: - The intro's promise

/** Seconds a question takes to answer on a phone: writing is slow, a tap is quick. */
const SECONDS: Readonly<Record<PublicFormQuestion['kind'], number>> = { text: 45, number: 15, single: 10, yesNo: 8, multiple: 15 };

/** "About M minutes": whole minutes, rounded up, never less than one. */
export function minutesFor(form: PublicForm): number {
  const seconds = form.questions.reduce((sum, question) => sum + SECONDS[question.kind], 0);
  return Math.max(1, Math.ceil(seconds / 60));
}
