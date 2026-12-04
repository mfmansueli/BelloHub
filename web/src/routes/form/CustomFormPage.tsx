// Cl-10: her own form through a form link (FORMS-B), one question per step, as the approved prototype draws it
// (cliIntro, cliQuestion, cliError, cliReview, cliDone). The intro says who asks and how long it takes; each step asks
// one question with the progress and whether it is required; the review shows every answer with a way back to change
// it; "Send" seals the answers in this browser with her inbox key (docs/06 section 3) and only the envelope leaves.
//
// The answers live in this component's state only: no storage, no URL, no console, no error report. The browser's Back
// goes to the step before, and leaving with answers written asks first (app/formHistory.ts). Her words (title, text,
// questions, options) carry no language on the wire, so the page marks none and lets each one keep its own direction.
// There are no points or results on this page: the published form carries none, and the page computes none.

import type { JSX } from 'preact';
import { useEffect, useRef, useState } from 'preact/hooks';

import type { ApiError } from '../../api/errors';
import { useFormHistory } from '../../app/formHistory';
import type { FormLinkContext, InboxKey, PublicForm, PublicFormQuestion, SealedEnvelope } from '../../api/types';
import { currentInboxKey, sealAndSend } from '../../crypto/submit';
import { Button } from '../../components/Button';
import { Option, OptionList } from '../../components/Choices';
import { ErrorNotice, Notice, StatusLine } from '../../components/Feedback';
import { TextArea, TextField } from '../../components/Field';
import { Icon } from '../../components/Icon';
import { ProHeader, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { LeaveSheet } from '../../components/LeaveSheet';
import { MessagePro } from '../../components/MessagePro';
import { useI18n } from '../../i18n';
import { useBringIntoView } from '../../lib/useBringIntoView';
import { whatsAppUrl } from '../../lib/whatsapp';
import { answerText, customLines, optionLabel } from './answerLines';
import {
  INTRO,
  buildFormPayload,
  firstProblem,
  fixedAnswer,
  hasDrafts,
  isChoice,
  minutesFor,
  nextStep,
  previousStep,
  problemOf,
  sameStep,
  textLimit,
  toggleOption,
  type Drafts,
  type Problem,
  type Step,
} from './customForm';
import { LinkEnded } from './LinkEnded';
import { LinkAnswered, LinkDone } from './LinkStates';
import { sendOutcome, type LinkEnd } from './sendOutcome';
import { useStepFocus } from './useStepFocus';

interface Props {
  readonly token: string;
  readonly link: FormLinkContext;
  readonly form: PublicForm;
}

export function CustomFormPage({ token, link, form }: Props): JSX.Element {
  const { t, locale } = useI18n();
  const pro = link.professional;
  const total = form.questions.length;
  const [drafts, setDrafts] = useState<Drafts>({});
  // She came from the review to change one answer: "Continue" takes her back there.
  const [returning, setReturning] = useState(false);
  // The question whose problem is shown: browser Back shows another question without it.
  const [problemAt, setProblemAt] = useState<number | null>(null);
  const [busy, setBusy] = useState(false);
  const [failure, setFailure] = useState<ApiError | null>(null);
  const [sealFailed, setSealFailed] = useState(false);
  const [refused, setRefused] = useState(false);
  const problemRef = useBringIntoView(sealFailed || refused || failure);
  const [done, setDone] = useState(false);
  const [answered, setAnswered] = useState(false);
  const [ended, setEnded] = useState<LinkEnd | null>(null);
  const envelope = useRef<SealedEnvelope | null>(null);
  // The key the answers are sealed to: the link's, or her new one after a rotation (WEB-09).
  const [inboxKey, setInboxKey] = useState<InboxKey | null>(link.inboxKey);
  const steps = useFormHistory<Step>({
    first: INTRO,
    same: sameStep,
    hasAnswers: hasDrafts(drafts),
    onLeave: () => {
      setDrafts({});
      envelope.current = null;
    },
  });
  const { step } = steps;
  useStepFocus(ended !== null ? 'ended' : step.kind === 'question' ? `q${String(step.index)}` : step.kind);
  // Back at the review, by its button or the browser's: the change is over.
  useEffect(() => {
    if (step.kind === 'review') setReturning(false);
  }, [step]);
  useDocumentTitle(done || answered || ended !== null ? null : step.kind === 'review' ? t('cl10.review.title') : form.title);

  if (answered) return <LinkAnswered professional={pro} />;
  if (done) return <LinkDone professional={pro} />;

  const leaving = <LeaveSheet asking={steps.asking} stay={steps.stay} leave={steps.leave} />;
  if (ended !== null) {
    return (
      <>
        <LinkEnded professional={pro} link="form" end={ended} answers={customLines(t, locale, form, drafts)} />
        {leaving}
      </>
    );
  }

  const top = (
    <header class="topbar">
      <ProHeader professional={pro} />
    </header>
  );

  const go = (next: Step): void => {
    setProblemAt(null);
    steps.move(next);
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
        setProblemAt(step.index);
        return;
      }
    }
    go(nextStep(step, total, returning));
  };

  const back = (): void => {
    if (step.kind === 'question' && returning) {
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
      go({ kind: 'question', index: blocked });
      setProblemAt(blocked);
      return;
    }
    setBusy(true);
    setFailure(null);
    setSealFailed(false);
    setRefused(false);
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
      steps.finish();
    } catch (error) {
      const outcome = sendOutcome(error, 'form');
      switch (outcome.kind) {
        case 'retry':
          setFailure(outcome.error);
          break;
        case 'key':
          setSealFailed(true);
          break;
        case 'refused':
          setRefused(true);
          break;
        case 'answered':
          setDrafts({});
          setAnswered(true);
          steps.finish();
          break;
        case 'ended':
          setEnded(outcome.end);
          steps.end();
          break;
      }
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
      <>
      <Screen mist top={top} bar={<Button onClick={proceed} testId="cl10-start">{t('cl10.start')}</Button>} footer>
        <div data-testid="cl10-intro">
          <Title><bdi dir="auto">{form.title}</bdi></Title>
          {form.details.trim() === '' ? null : <p class="lead"><bdi dir="auto">{form.details}</bdi></p>}
          <p class="meta mt-sm" data-testid="cl10-length">
            {t('cl10.questions', { count: total })} · {t('cl10.minutes', { count: minutesFor(form) })}
          </p>
        </div>
        {sealedNote}
        <p class="meta">{t('cl10.justYou')}</p>
      </Screen>
      {leaving}
      </>
    );
  }

  if (step.kind === 'review') {
    return (
      <>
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
                <span class="review-question"><bdi dir="auto">{question.text}</bdi></span>
                {/* Her answer may be in another script than the page (Portuguese typed on an Arabic page): auto keeps its punctuation where she typed it. */}
                <b class="review-answer" dir="auto" data-testid={`cl10-review-answer-${String(index)}`}>{answerText(t, locale, question, drafts[question.id]) ?? t('cl10.notAnswered')}</b>
              </div>
              <Button variant="link" disabled={busy} onClick={() => { change(index); }} testId={`cl10-change-${String(index)}`}>
                {t('cl10.change')}
                <span class="sr-only"> <bdi dir="auto">{question.text}</bdi></span>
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
        {refused ? (
          <div class="stack-sm" ref={problemRef}>
            <Notice kind="warning" icon="alert" live="assertive" testId="send-refused">{t('cl10.err.refused', { name: pro.firstName })}</Notice>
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
      {leaving}
      </>
    );
  }

  const question = form.questions[step.index];
  if (question === undefined) return <Screen top={top}>{null}</Screen>;
  const draft = drafts[question.id];
  const problem = problemAt === step.index ? problemOf(question, draft, locale) : null;
  return (
    <>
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
        <Title><bdi dir="auto">{question.text}</bdi></Title>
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
    {leaving}
    </>
  );
}

interface AnswerProps {
  readonly question: PublicFormQuestion;
  readonly draft: string | readonly string[] | undefined;
  readonly problem: Problem | null;
  readonly onChange: (value: string | readonly string[]) => void;
  readonly maxLength: number;
}

/** The control for one question: a text box, a number field, or a list with a check (radios, or checkboxes for multiple). */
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
      {error === undefined ? null : (
        <p class="field-error" id="cl10-error" role="alert">
          <Icon name="alert" />
          <span>{error}</span>
        </p>
      )}
    </fieldset>
  );
}
