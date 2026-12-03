// Cl-10: her own form through a form link (FORMS-B), one question per step, as the approved prototype draws it
// (cliIntro, cliQuestion, cliError, cliReview, cliDone). The intro says who asks and how long it takes; each step asks
// one question with the progress and whether it is required; the review shows every answer with a way back to change
// it; "Send" seals the answers in this browser with her inbox key (docs/06 section 3) and only the envelope leaves.
//
// The answers live in this component's state only: no storage, no URL, no console, no error report. There are no
// points or results on this page: the published form carries none, and the page computes none.

import type { JSX } from 'preact';
import { useLayoutEffect, useRef, useState } from 'preact/hooks';

import { ApiError } from '../../api/errors';
import type { FormLinkContext, InboxKey, PublicForm, PublicFormQuestion, SealedEnvelope } from '../../api/types';
import { SealError } from '../../crypto/envelope';
import { currentInboxKey, sealAndSend } from '../../crypto/submit';
import { Button } from '../../components/Button';
import { Option } from '../../components/Choices';
import { ErrorNotice, Notice, StatusLine } from '../../components/Feedback';
import { TextArea, TextField } from '../../components/Field';
import { Icon } from '../../components/Icon';
import { ProHeader, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { MessagePro } from '../../components/MessagePro';
import { useI18n, type Translate } from '../../i18n';
import { useBringIntoView } from '../../lib/useBringIntoView';
import { whatsAppUrl } from '../../lib/whatsapp';
import {
  INTRO,
  answerOf,
  buildFormPayload,
  firstProblem,
  fixedAnswer,
  isChoice,
  minutesFor,
  nextStep,
  previousStep,
  problemOf,
  textLimit,
  toggleOption,
  type Drafts,
  type Problem,
  type Step,
} from './customForm';
import { LinkAnswered, LinkDone } from './LinkStates';

interface Props {
  readonly token: string;
  readonly link: FormLinkContext;
  readonly form: PublicForm;
}

/** Each step is a new screen to a screen reader: from the second one on, focus goes to its heading. */
function useStepFocus(key: string): void {
  const first = useRef(true);
  useLayoutEffect(() => {
    if (first.current) {
      first.current = false;
      return;
    }
    window.scrollTo(0, 0);
    document.getElementById('page-title')?.focus({ preventScroll: true });
  }, [key]);
}

function optionLabel(t: Translate, id: string, text: string): string {
  const fixed = fixedAnswer(id);
  return fixed === 'yes' ? t('common.yes') : fixed === 'no' ? t('common.no') : text;
}

/** How an answer reads on the review: the option words, the number in the page's digits, or the text as typed. */
function summaryOf(t: Translate, locale: string, question: PublicFormQuestion, draft: string | readonly string[] | undefined): string {
  const value = answerOf(question, draft, locale);
  if (value === null) return t('cl10.notAnswered');
  if ('choices' in value) {
    return value.choices.map((id) => optionLabel(t, id, question.options.find((option) => option.id === id)?.text ?? '')).join(', ');
  }
  if ('number' in value) return new Intl.NumberFormat(locale).format(value.number);
  return value.text;
}

export function CustomFormPage({ token, link, form }: Props): JSX.Element {
  const { t, locale } = useI18n();
  const pro = link.professional;
  const total = form.questions.length;
  const [step, setStep] = useState<Step>(INTRO);
  const [drafts, setDrafts] = useState<Drafts>({});
  // She came from the review to change one answer: "Continue" takes her back there.
  const [returning, setReturning] = useState(false);
  const [showProblem, setShowProblem] = useState(false);
  const [busy, setBusy] = useState(false);
  const [failure, setFailure] = useState<unknown>(null);
  const [sealFailed, setSealFailed] = useState(false);
  const problemRef = useBringIntoView(sealFailed || failure);
  const [done, setDone] = useState(false);
  const [answered, setAnswered] = useState(false);
  const envelope = useRef<SealedEnvelope | null>(null);
  // The key the answers are sealed to: the link's, or her new one after a rotation (WEB-09).
  const [inboxKey, setInboxKey] = useState<InboxKey | null>(link.inboxKey);
  useStepFocus(step.kind === 'question' ? `q${String(step.index)}` : step.kind);
  useDocumentTitle(done || answered ? null : step.kind === 'review' ? t('cl10.review.title') : form.title);

  if (answered) return <LinkAnswered professional={pro} />;
  if (done) return <LinkDone professional={pro} />;

  const top = (
    <header class="topbar">
      <ProHeader professional={pro} />
    </header>
  );

  const go = (next: Step): void => {
    setShowProblem(false);
    setStep(next);
  };

  const setDraft = (id: string, value: string | readonly string[]): void => {
    // A changed answer makes a sealed envelope stale: seal again from what is on the screen.
    envelope.current = null;
    setDrafts((current) => ({ ...current, [id]: value }));
  };

  const proceed = (): void => {
    if (step.kind === 'question') {
      const question = form.questions[step.index];
      if (question !== undefined && problemOf(question, drafts[question.id], locale) !== null) {
        setShowProblem(true);
        return;
      }
    }
    const next = nextStep(step, total, returning);
    if (next.kind === 'review') setReturning(false);
    go(next);
  };

  const back = (): void => {
    if (step.kind === 'question' && returning) {
      setReturning(false);
      go({ kind: 'review' });
      return;
    }
    go(previousStep(step, total));
  };

  const change = (index: number): void => {
    setReturning(true);
    go({ kind: 'question', index });
  };

  const send = async (): Promise<void> => {
    const blocked = firstProblem(form, drafts, locale);
    if (blocked !== null) {
      setReturning(true);
      setStep({ kind: 'question', index: blocked });
      setShowProblem(true);
      return;
    }
    setBusy(true);
    setFailure(null);
    setSealFailed(false);
    try {
      await sealAndSend({
        token,
        link: 'form',
        kind: 'form',
        payload: () => buildFormPayload(form, drafts, { linkId: link.linkId, localeId: locale, now: new Date() }),
        inboxKey,
        sealed: envelope.current,
        freshKey: () => currentInboxKey(pro.slug),
        keep: (sealed, key) => {
          envelope.current = sealed;
          setInboxKey(key);
        },
      });
      // Done: nothing she typed stays in memory.
      setDrafts({});
      setDone(true);
    } catch (error) {
      // A seal that cannot be made, or her key changed and her page does not name the new one yet.
      if (error instanceof SealError || (error instanceof ApiError && error.code === 'keyMismatch')) setSealFailed(true);
      else if (error instanceof ApiError && error.code === 'alreadyAnswered') setAnswered(true);
      else setFailure(error instanceof ApiError ? error : new ApiError('network'));
    } finally {
      setBusy(false);
    }
  };

  const sealedNote = (
    <StatusLine tone="success" icon="lock" testId="cl10-sealed-note">
      {t('cl10.sealedNote', { name: pro.firstName })}
    </StatusLine>
  );

  if (step.kind === 'intro') {
    return (
      <Screen top={top} bar={<Button onClick={proceed} testId="cl10-start">{t('cl10.start')}</Button>} footer>
        <div data-testid="cl10-intro">
          <Title>{form.title}</Title>
          {form.details.trim() === '' ? null : <p class="lead">{form.details}</p>}
          <p class="meta mt-sm" data-testid="cl10-length">
            {t('cl10.questions', { count: total })} · {t('cl10.minutes', { count: minutesFor(form) })}
          </p>
        </div>
        {sealedNote}
        <p class="meta">{t('cl10.justYou')}</p>
      </Screen>
    );
  }

  if (step.kind === 'review') {
    return (
      <Screen
        top={top}
        bar={
          <>
            <Button busy={busy} onClick={() => { void send(); }} testId="cl10-send">{t('cl10.send')}</Button>
            <Button variant="tertiary" disabled={busy} onClick={back} testId="cl10-back">{t('common.back')}</Button>
          </>
        }
        footer
      >
        <Title>{t('cl10.review.title')}</Title>
        <ul class="card card-flush list" data-testid="cl10-review">
          {form.questions.map((question, index) => (
            <li key={question.id} class="list-row">
              <div class="grow">
                <span class="review-question">{question.text}</span>
                {/* Her answer may be in another script than the page (Portuguese typed on an Arabic page): auto keeps its punctuation where she typed it. */}
                <b class="review-answer" dir="auto" data-testid={`cl10-review-answer-${String(index)}`}>{summaryOf(t, locale, question, drafts[question.id])}</b>
              </div>
              <Button variant="link" disabled={busy} onClick={() => { change(index); }} testId={`cl10-change-${String(index)}`}>
                {t('cl10.change')}
                <span class="sr-only"> {question.text}</span>
              </Button>
            </li>
          ))}
        </ul>
        {sealedNote}
        {sealFailed ? (
          <div class="stack-sm" ref={problemRef}>
            <Notice kind="warning" icon="alert" live="assertive" testId="seal-failed">{t('cl4.err.key', { name: pro.firstName })}</Notice>
            <MessagePro url={whatsAppUrl(pro.whatsappE164, t('wa.sealFailed', { name: pro.firstName }))} name={pro.firstName} variant="secondary" />
          </div>
        ) : null}
        {failure === null ? null : (
          <div class="stack-sm" ref={problemRef}>
            <ErrorNotice error={failure} />
            <p class="meta" data-testid="retry-hint">{t('cl4.err.send')}</p>
          </div>
        )}
      </Screen>
    );
  }

  const question = form.questions[step.index];
  if (question === undefined) return <Screen top={top}>{null}</Screen>;
  const draft = drafts[question.id];
  const problem = showProblem ? problemOf(question, draft, locale) : null;
  return (
    <Screen
      top={top}
      bar={
        <>
          <Button onClick={proceed} testId="cl10-continue">{t('common.continue')}</Button>
          <Button variant="tertiary" onClick={back} testId="cl10-back">{t('common.back')}</Button>
        </>
      }
    >
      <div>
        <div class="progress" aria-hidden="true" data-testid="cl10-progress">
          {form.questions.map((item, index) => (
            <i key={item.id} class={index <= step.index ? 'on' : ''} />
          ))}
        </div>
        <p class="meta mt-md" data-testid="cl10-step">
          {t('cl10.step', { current: step.index + 1, total })} · {question.isRequired ? t('cl10.required') : t('cl10.optional')}
        </p>
        <Title>{question.text}</Title>
      </div>
      <Answer
        key={question.id}
        question={question}
        draft={draft}
        problem={problem}
        maxLength={textLimit(form)}
        onChange={(value) => {
          setDraft(question.id, value);
        }}
      />
    </Screen>
  );
}

interface AnswerProps {
  readonly question: PublicFormQuestion;
  readonly draft: string | readonly string[] | undefined;
  readonly problem: Problem | null;
  readonly onChange: (value: string | readonly string[]) => void;
  readonly maxLength: number;
}

/** The control for one question: a text box, a number field, or option cards (radios, or checkboxes for multiple). */
function Answer({ question, draft, problem, onChange, maxLength }: AnswerProps): JSX.Element {
  const { t, locale } = useI18n();
  const error =
    problem === 'number'
      ? t('cl10.err.number', { example: new Intl.NumberFormat(locale).format(1.5) })
      : problem === 'required'
        ? t('cl10.err.required')
        : undefined;
  const text = typeof draft === 'string' ? draft : '';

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
      {isChoice(question)
        ? question.options.map((option) => (
            <Option
              key={option.id}
              type={multiple ? 'checkbox' : 'radio'}
              name={`q-${question.id}`}
              value={option.id}
              checked={picked.includes(option.id)}
              onChange={() => {
                onChange(toggleOption(question, draft, option.id));
              }}
              title={optionLabel(t, option.id, option.text)}
              testId={`cl10-option-${fixedAnswer(option.id) ?? option.id}`}
            />
          ))
        : null}
      {error === undefined ? null : (
        <p class="field-error" id="cl10-error" role="alert">
          <Icon name="alert" />
          <span>{error}</span>
        </p>
      )}
    </fieldset>
  );
}
