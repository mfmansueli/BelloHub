// Cl-10: the control for one question of her own form: a text box (one line for a date, a phone or an e-mail), a
// number field, or a list with a check (radios, or checkboxes for multiple) with an optional "Details" box under it
// when her form asks for one. Photo and file requests have their own steps (requests/PhotoStep, requests/FileStep),
// and so does a signature (SignatureStep).

import type { JSX } from 'preact';

import type { PublicFormQuestion } from '../../api/types';
import { Option, OptionList } from '../../components/Choices';
import { TextArea, TextField } from '../../components/Field';
import { Icon } from '../../components/Icon';
import { useI18n } from '../../i18n';
import { optionLabel } from './answerLines';
import { DETAILS_LIMIT, fixedAnswer, isChoice, toggleOption, type Problem } from './customForm';

interface AnswerProps {
  readonly question: PublicFormQuestion;
  readonly draft: string | readonly string[] | undefined;
  readonly problem: Problem | null;
  readonly onChange: (value: string | readonly string[]) => void;
  readonly maxLength: number;
  /** The few words after a choice, when the question asks for them. */
  readonly details?: string;
  readonly onDetails?: (value: string) => void;
}

/** The control for one question: a text box, a number field, or a list with a check (radios, or checkboxes for multiple). */
export function Answer({ question, draft, problem, onChange, maxLength, details, onDetails }: AnswerProps): JSX.Element {
  const { t, locale } = useI18n();
  const error =
    problem === 'number'
      ? t('cl10.err.number', { example: new Intl.NumberFormat(locale).format(1.5) })
      : problem === 'required'
        ? t('cl10.err.required')
        : undefined;
  const text = typeof draft === 'string' ? draft : '';

  if (question.kind === 'text' && (question.input === 'date' || question.input === 'phone' || question.input === 'email')) {
    // A date stays words she types in her own way ("12/03/1990", "3 de março"): the app shows it as written.
    const phone = question.input === 'phone';
    const email = question.input === 'email';
    return (
      <TextField label={question.text} labelHidden value={text} onInput={onChange} type={phone ? 'tel' : email ? 'email' : 'text'} inputMode={phone ? 'tel' : email ? 'email' : 'text'} autoComplete={phone ? 'tel' : email ? 'email' : 'off'} sensitive maxLength={Math.min(maxLength, 120)} dir={phone || email ? 'ltr' : 'auto'} error={error} testId={`cl10-answer-${question.input}`} />
    );
  }
  if (question.kind === 'text') {
    return (
      <TextArea label={question.text} labelHidden value={text} onInput={onChange} placeholder={t('cl4.writeHere')} sensitive rows={4} maxLength={maxLength} error={error} testId="cl10-answer-text" />
    );
  }
  if (question.kind === 'number') {
    return (
      <TextField label={question.text} labelHidden value={text} onInput={onChange} inputMode="decimal" sensitive maxLength={24} dir="ltr" error={error} testId="cl10-answer-number" />
    );
  }

  const picked = Array.isArray(draft) ? (draft as readonly string[]) : [];
  const multiple = question.kind === 'multiple';
  return (
    <fieldset role={multiple ? 'group' : 'radiogroup'} aria-labelledby="page-title" aria-describedby={error === undefined ? undefined : 'cl10-error'}>
      {isChoice(question) ? (
        <OptionList>
          {question.options.map((option) => (
            <Option
              key={option.id}
              type={multiple ? 'checkbox' : 'radio'}
              name={`q-${question.id}`}
              value={option.id}
              checked={picked.includes(option.id)}
              onChange={() => {
                onChange(toggleOption(question, draft, option.id));
              }}
              title={<bdi dir="auto">{optionLabel(t, option.id, option.text)}</bdi>}
              testId={`cl10-option-${fixedAnswer(option.id) ?? option.id}`}
            />
          ))}
        </OptionList>
      ) : null}
      {question.asksDetails === true && onDetails !== undefined ? (
        <div class="mt-md">
          <TextArea label={t('cl10.details')} value={details ?? ''} onInput={onDetails} optional sensitive rows={2} maxLength={DETAILS_LIMIT} testId="cl10-answer-details" />
        </div>
      ) : null}
      {error === undefined ? null : (
        <p class="field-error" id="cl10-error" role="alert">
          <Icon name="alert" />
          <span>{error}</span>
        </p>
      )}
    </fieldset>
  );
}
