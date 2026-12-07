// The answers as words, for the review and for the end of a link that closed while they were being written. Made only
// to be shown on this page.

import type { FormQuestion, PublicForm, PublicFormQuestion } from '../../api/types';
import type { AnswerValue } from '../../crypto/envelope';
import type { Translate } from '../../i18n';
import { pickLocalized, type LocaleId } from '../../lib/locales';
import { langAttribute } from '../../lib/text';
import { answerOf, fixedAnswer, type Drafts } from './customForm';
import { isAnswered, showsDetails, visibleQuestions, type IntakeState } from './payload';

export interface AnswerLine {
  readonly key: string;
  readonly question: string;
  /** The question's language, only when it is known and is not the page's. */
  readonly lang?: string | undefined;
  readonly answer: string;
}

export function optionLabel(t: Translate, id: string, text: string): string {
  const fixed = fixedAnswer(id);
  return fixed === 'yes' ? t('common.yes') : fixed === 'no' ? t('common.no') : text;
}

/** How an answer reads: the option words, the number in the page's digits, or the text as typed. Null when blank. */
export function answerText(t: Translate, locale: string, question: PublicFormQuestion, draft: string | readonly string[] | undefined): string | null {
  const value = answerOf(question, draft, locale);
  if (value === null) return null;
  if ('choices' in value) {
    return value.choices.map((id) => optionLabel(t, id, question.options.find((option) => option.id === id)?.text ?? '')).join(', ');
  }
  if ('number' in value) return new Intl.NumberFormat(locale).format(value.number);
  if ('signature' in value) return t('cl10.signed', { name: value.signature.name });
  return value.text;
}

/** What is written in her own form. A number the page cannot read yet is kept as typed: she wrote it. */
export function customLines(t: Translate, locale: string, form: PublicForm, drafts: Drafts): AnswerLine[] {
  return form.questions.flatMap((question) => {
    const draft = drafts[question.id];
    const answer = answerText(t, locale, question, draft) ?? (typeof draft === 'string' ? draft.trim() : '');
    return answer === '' ? [] : [{ key: question.id, question: question.text, answer }];
  });
}

function intakeText(t: Translate, locale: LocaleId, pageDefault: LocaleId, question: FormQuestion, value: AnswerValue): string {
  if (typeof value === 'boolean') return t(value ? 'common.yes' : 'common.no');
  const label = (option: string): string => {
    const found = (question.options ?? []).find((item) => item.value === option);
    return pickLocalized(found?.label, locale, pageDefault)?.text ?? option;
  };
  return typeof value === 'string' ? (question.kind === 'choice' ? label(value) : value.trim()) : value.map(label).join(', ');
}

/** What is written in the health form, in the order of its questions. */
export function intakeLines(t: Translate, locale: LocaleId, pageDefault: LocaleId, questions: readonly FormQuestion[], state: IntakeState): AnswerLine[] {
  const lines = visibleQuestions(questions, state.isForMinor).flatMap((question): AnswerLine[] => {
    const value = state.answers[question.key];
    if (value === undefined || !isAnswered(value)) return [];
    const label = pickLocalized(question.label, locale, pageDefault);
    // A yes keeps the details she wrote under it, so the copy loses nothing (12.2, D198).
    const detail = showsDetails(question, value) ? (state.details[question.key]?.trim() ?? '') : '';
    const answer = intakeText(t, locale, pageDefault, question, value);
    return [{ key: question.key, question: label?.text ?? question.key, lang: langAttribute(label, locale), answer: detail === '' ? answer : `${answer} · ${detail}` }];
  });
  const minorName = state.minorName.trim();
  return state.isForMinor && minorName !== '' ? [...lines, { key: 'minorName', question: t('cl4.minor.name'), answer: minorName }] : lines;
}
