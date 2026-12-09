// Cl-10, her own form through a form link (FORMS-B, forms-link-contract.md): the rules, pure. Which step shows, what a
// question still needs, how a typed number is read in the page language, the minutes the intro promises, and the
// `form` payload that gets sealed. Nothing here stores or sends anything; the answers live only in the component.
// The published form carries no points, values or results, so nothing here can score an answer, and nothing does.

import { NO_OPTION_ID, YES_OPTION_ID } from '../../api/parse';
import type { PublicForm, PublicFormQuestion } from '../../api/types';
import type { FormAnswer, FormAnswerValue, FormAnswersPayload, FormItemPayload, FormItemRef, FormSignatureValue } from '../../crypto/envelope';
import { toAsciiDigits } from '../../lib/digits';

/** What is on the screen for each question, by question id: the words or number as typed, or the chosen option ids. */
export type Drafts = Readonly<Record<string, string | readonly string[]>>;

/**
 * D224: the first question is the first page (W1: who sent it, how long it takes and the privacy line sit above it), so
 * there is no intro step. `sign` is the signature's own screen for the signature question at `index` (W5); `review`
 * shows only when her form has more than one part (W6a).
 */
export type Step = { readonly kind: 'question'; readonly index: number } | { readonly kind: 'sign'; readonly index: number } | { readonly kind: 'review' };

export const FIRST: Step = { kind: 'question', index: 0 };

export function sameStep(a: Step, b: Step): boolean {
  if (a.kind === 'review' || b.kind === 'review') return a.kind === b.kind;
  return a.kind === b.kind && a.index === b.index;
}

/** Something is written or chosen that leaving the page would lose. */
export function hasDrafts(drafts: Drafts): boolean {
  return Object.values(drafts).some((draft) => (typeof draft === 'string' ? draft.trim() !== '' : draft.length > 0));
}

/** Why "Continue" does not move on: a required question left blank, a number the page cannot read, or a signature without a name or a drawing. */
export type Problem = 'required' | 'number' | 'signature';

/** The signatures drawn so far, by question id. In memory only, like the drafts. */
export type Signatures = Readonly<Record<string, FormSignatureValue>>;

// MARK: - Sections, details and signatures (form import fidelity, C1, C3, C5)

/** The questions the client answers, one per step: her form without its section headings. */
export function stepQuestions(form: PublicForm): PublicForm {
  return { ...form, questions: form.questions.filter((question) => question.kind !== 'section') };
}

/** The section and subsection a question sits under in her form, for the step's eyebrow. */
export function headingsOf(form: PublicForm, questionId: string): { readonly section?: string; readonly subsection?: string } {
  let section: string | undefined;
  let subsection: string | undefined;
  for (const question of form.questions) {
    if (question.id === questionId) break;
    if (question.kind !== 'section') continue;
    if ((question.section?.level ?? 1) >= 2) {
      subsection = question.text;
    } else {
      section = question.text;
      subsection = undefined;
    }
  }
  return { ...(section === undefined ? {} : { section }), ...(subsection === undefined ? {} : { subsection }) };
}

/** One part of her form (W2a): the questions under one of her top-level headings, by their place among the steps. */
export interface FormPart {
  /** Her heading; absent for the questions before her first heading. */
  readonly title?: string;
  readonly indexes: readonly number[];
}

/** Her form's parts: each top-level heading starts one, and the questions before the first heading make one too. */
export function partsOf(form: PublicForm): readonly FormPart[] {
  const parts: { title?: string; indexes: number[] }[] = [];
  let current: { title?: string; indexes: number[] } | null = null;
  let index = 0;
  for (const question of form.questions) {
    if (question.kind === 'section') {
      if ((question.section?.level ?? 1) >= 2) continue;
      current = { title: question.text, indexes: [] };
      parts.push(current);
      continue;
    }
    if (current === null) {
      current = { indexes: [] };
      parts.push(current);
    }
    current.indexes.push(index);
    index += 1;
  }
  return parts.filter((part) => part.indexes.length > 0);
}

/** The part a step's question belongs to, as "Part 2 of 3" with its heading; null when her form has one part. */
export function partOf(parts: readonly FormPart[], index: number): { readonly number: number; readonly total: number; readonly title?: string } | null {
  if (parts.length < 2) return null;
  const at = parts.findIndex((part) => part.indexes.includes(index));
  if (at < 0) return null;
  const part = parts[at];
  return { number: at + 1, total: parts.length, ...(part?.title === undefined ? {} : { title: part.title }) };
}

/** W6a: "Check your answers" only for a form of more than one part; a shorter one sends from its last question. */
export function hasReview(form: PublicForm): boolean {
  return partsOf(form).length > 1;
}

/** Where the few words after a choice are kept in the drafts. */
export function detailsKey(questionId: string): string {
  return `${questionId}#details`;
}

/** The longest details text after a choice: a few words, as the app's review shows them. */
export const DETAILS_LIMIT = 300;

/** SHA-256 of the words signed, as the app checks them (`ConsentTextHash`): their UTF-8 bytes as they arrived. */
export async function textHashOf(text: string): Promise<string> {
  const digest = new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text)));
  return Array.from(digest, (byte) => byte.toString(16).padStart(2, '0')).join('');
}

/** A signature step is done with a name and a drawing (or her typed name as the drawing). */
export function signatureProblem(question: PublicFormQuestion, signature: FormSignatureValue | undefined): Problem | null {
  if (question.kind !== 'signature') return null;
  const done = signature !== undefined && signature.name.trim() !== '' && signature.png !== '';
  return question.isRequired && !done ? 'signature' : null;
}

/** D188: a photo or file request, answered with items sealed one by one instead of words or choices. */
export function isRequest(question: PublicFormQuestion): boolean {
  return question.kind === 'photo' || question.kind === 'file';
}

export function isChoice(question: PublicFormQuestion): boolean {
  return question.kind === 'single' || question.kind === 'multiple' || question.kind === 'yesNo';
}

/** The yes/no option a fixed id stands for (the ids may arrive in either case). */
export function fixedAnswer(id: string): 'yes' | 'no' | null {
  const upper = id.toUpperCase();
  return upper === YES_OPTION_ID ? 'yes' : upper === NO_OPTION_ID ? 'no' : null;
}

// MARK: - Steps

/** The last question of a form with no review: its button sends the answers. */
export function sendsHere(step: Step, total: number, review: boolean): boolean {
  return !review && step.kind === 'question' && step.index >= total - 1;
}

/** After "Continue": the next question, then the review. Coming from the review, back to it. */
export function nextStep(step: Step, total: number, returning = false): Step {
  if (step.kind === 'review') return step;
  if (returning) return { kind: 'review' };
  const next = step.index + 1;
  return next < total ? { kind: 'question', index: next } : { kind: 'review' };
}

/** After "Back": the question before, and the last question before the review. The first question has none. */
export function previousStep(step: Step, total: number): Step {
  if (step.kind === 'review') return total > 0 ? { kind: 'question', index: total - 1 } : FIRST;
  if (step.kind === 'sign') return { kind: 'question', index: step.index };
  return step.index > 0 ? { kind: 'question', index: step.index - 1 } : step;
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
  // A request's photos and files travel in their own envelopes and are listed in `items`, never as an answer.
  if (isRequest(question)) return null;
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
  // A request is checked on the items it has (`requestProblem`), which the screen keeps apart from the drafts; a
  // signature on its drawing (`signatureProblem`); a heading is never answered.
  if (isRequest(question) || question.kind === 'signature' || question.kind === 'section') return null;
  if (question.kind === 'number' && typed(draft).trim() !== '' && readNumber(typed(draft), locale) === null) return 'number';
  return question.isRequired && answerOf(question, draft, locale) === null ? 'required' : null;
}

/** The first question that still stops the send, so the review can take her straight to it. */
export function firstProblem(form: PublicForm, drafts: Drafts, locale: string, signatures: Signatures = {}): number | null {
  const index = form.questions.findIndex(
    (question) => problemOf(question, drafts[question.id], locale) !== null || signatureProblem(question, signatures[question.id]) !== null,
  );
  return index < 0 ? null : index;
}

export interface PayloadInput {
  readonly linkId: string;
  readonly localeId: string;
  readonly now: Date;
  /** D188: the photos and files already sealed and sent for this answer, in the order they were sent. */
  readonly items?: readonly FormItemRef[];
  /** D188 (C3): when the client ticked the authorization box (required when `items` is not empty). */
  readonly authorizedAt?: Date;
  /** Form import fidelity (C5): the signature steps she signed. */
  readonly signatures?: Signatures;
}

export function buildFormPayload(form: PublicForm, drafts: Drafts, input: PayloadInput): FormAnswersPayload {
  const answers: FormAnswer[] = [];
  for (const question of form.questions) {
    const signature = input.signatures?.[question.id];
    if (question.kind === 'signature') {
      if (signature !== undefined && signatureProblem({ ...question, isRequired: true }, signature) === null) {
        answers.push({ questionID: question.id, value: { signature: { ...signature, name: signature.name.trim() } } });
      }
      continue;
    }
    const value = answerOf(question, drafts[question.id], input.localeId);
    const details = question.asksDetails === true ? typed(drafts[detailsKey(question.id)]).trim().slice(0, DETAILS_LIMIT) : '';
    // Details without a choice still reach her: the words are what she wrote.
    const answered = value ?? (details === '' ? null : { choices: [] });
    if (answered !== null) answers.push({ questionID: question.id, value: answered, ...(details === '' ? {} : { details }) });
  }
  const items = input.items ?? [];
  return {
    schema: 1,
    linkId: input.linkId,
    formID: form.formID,
    version: form.version,
    localeId: input.localeId,
    answers,
    ...(items.length > 0 ? { items } : {}),
    ...(input.authorizedAt ? { authorization: { textVersion: AUTHORIZATION_TEXT_VERSION, agreedAt: input.authorizedAt.toISOString() } } : {}),
    submittedAt: input.now.toISOString(),
  };
}

// MARK: - Photo and file requests (D188, C1-C4)

/** The limits of the app's `FormRequestRules` and the server's `REQUEST`: change them together. */
export const REQUEST_LIMITS = {
  photoCount: 6,
  fileCount: 3,
  itemsPerForm: 20,
  /** The long side of a photo after the page shrinks it. */
  photoSide: 2048,
  photoBytes: 3 * 1024 * 1024,
  fileBytes: 10 * 1024 * 1024,
} as const;

/** What the page takes as a file (C2): a PDF or a photo. */
export const FILE_TYPES: readonly string[] = ['application/pdf', 'image/jpeg', 'image/png', 'image/heic'];

/**
 * The version of the authorization box's words (C3). The proof the answer keeps names it, so a change of the words is
 * a new version here, in the same change as the words.
 */
export const AUTHORIZATION_TEXT_VERSION = '2026-12-3';

/** How many photos or files a request asks for (1 when the wire says nothing). */
export function requestCount(question: PublicFormQuestion): number {
  if (question.kind === 'photo') return question.photo?.count ?? 1;
  if (question.kind === 'file') return question.file?.count ?? 1;
  return 0;
}

/** Whether the form asks for photos or files, so the authorization box shows before Send. */
export function asksForItems(form: PublicForm): boolean {
  return form.questions.some(isRequest);
}

/** A required request with no item sent stops "Continue"; an optional one never does, and more than asked never goes. */
export function requestProblem(question: PublicFormQuestion, sent: number): Problem | null {
  if (!isRequest(question)) return null;
  return question.isRequired && sent === 0 ? 'required' : null;
}

/** Whether a file the client picked can be sent: an accepted type, not empty, at most 10 MB. */
export function acceptsFile(type: string, bytes: number): boolean {
  return FILE_TYPES.includes(type.toLowerCase()) && bytes > 0 && bytes <= REQUEST_LIMITS.fileBytes;
}

export interface ItemInput {
  readonly linkId: string;
  readonly question: PublicFormQuestion;
  /** Its place in the request: 0, 1, … up to the request's count. */
  readonly index: number;
  readonly contentType: string;
  /** The bytes as base64 (standard alphabet, no `data:` prefix). */
  readonly data: string;
  readonly fileName?: string;
  readonly now: Date;
}

/** The plaintext of one `formPhoto` or `formFile` envelope. Throws when the question is not a request. */
export function buildFormItemPayload(input: ItemInput): FormItemPayload {
  const { question } = input;
  if (!isRequest(question)) throw new Error('not a photo or file request');
  const photo = question.kind === 'photo';
  return {
    schema: 1,
    linkId: input.linkId,
    questionID: question.id,
    index: input.index,
    ...(photo ? { purpose: question.photo?.purpose ?? 'before' } : {}),
    ...(!photo && input.fileName !== undefined ? { fileName: input.fileName.slice(0, 120) } : {}),
    contentType: photo ? 'image/jpeg' : input.contentType.toLowerCase(),
    data: input.data,
    submittedAt: input.now.toISOString(),
  };
}

/** The envelope kind an item of this request is sealed as. */
export function itemKindOf(question: PublicFormQuestion): 'formPhoto' | 'formFile' {
  return question.kind === 'photo' ? 'formPhoto' : 'formFile';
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
const SECONDS: Readonly<Record<PublicFormQuestion['kind'], number>> = {
  text: 45,
  number: 15,
  single: 10,
  yesNo: 8,
  multiple: 15,
  // Finding the photo or the file and sending it (the app's `FormPageRules` says the same).
  photo: 30,
  file: 30,
  // A heading is read in passing; signing is reading the words, the name and the drawing.
  section: 0,
  signature: 30,
};

/** "About M minutes": whole minutes, rounded up, never less than one. */
export function minutesFor(form: PublicForm): number {
  const seconds = form.questions.reduce((sum, question) => sum + SECONDS[question.kind], 0);
  return Math.max(1, Math.ceil(seconds / 60));
}
