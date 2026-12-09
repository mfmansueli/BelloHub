// Cl-4: the health form, sealed in her browser (docs/06 section 3, docs/10 section 5). It opens from a booking's link
// (`/m/{token}/form`) or, with no visit behind it, from a form link (`/f/{token}`, FORMS-B), which only changes where
// the envelope goes and what the page offers after it: a form link has no appointment to go back to.
//
//  - The questions come from the professional's template; the answers live in this component's state only.
//    No localStorage, sessionStorage, cookie, URL, console or error report ever sees one. Leaving the page with answers
//    written asks first (app/formHistory.ts), and a link that ends meanwhile keeps them on the screen (LinkEnded.tsx).
//  - Autofill and spellcheck are off on every field that can hold a health answer.
//  - On submit the answers become one JSON payload, sealed with the professional's public key by hpke-js (a lazy
//    chunk), and the only thing that leaves the browser is the envelope.
//  - Bello Hub writes no consent text (D55). G7 (D200): when her booking asks for a consent and she has one by link,
//    the page shows HER words right after the health form is sent (BookingConsentStep), signed and sealed the same
//    way as a consent link. A visit for someone under 18 only switches the questions and asks the young person's name.

import type { JSX } from 'preact';
import { useRef, useState } from 'preact/hooks';

import type { ApiError } from '../../api/errors';
import type { FormContext } from '../../api/types';
import { useFormHistory } from '../../app/formHistory';
import { TokenLayout } from '../../app/TokenLayout';
import { manageRoute } from '../../app/router';
import { api } from '../../api/client';
import { currentInboxKey, sealAndSend } from '../../crypto/submit';
import type { InboxKey, SealedEnvelope } from '../../api/types';
import { Button, LinkButton } from '../../components/Button';
import { Segmented } from '../../components/Choices';
import { ErrorNotice, Notice, Seal, StatusLine } from '../../components/Feedback';
import { TextField } from '../../components/Field';
import { Icon } from '../../components/Icon';
import { Footer, ProHeader, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { LeaveSheet } from '../../components/LeaveSheet';
import { MessagePro } from '../../components/MessagePro';
import { useBringIntoView } from '../../lib/useBringIntoView';
import { whatsAppUrl } from '../../lib/whatsapp';
import { useI18n } from '../../i18n';
import { ltr } from '../../lib/bidi';
import { intakeLines } from './answerLines';
import { BookingConsentStep } from './consent/BookingConsentStep';
import { LinkEnded } from './LinkEnded';
import { LinkAnswered, LinkDone } from './LinkStates';
import { EMPTY_INTAKE, buildIntakePayload, hasIntakeAnswers, intakeProblems, visibleQuestions, type IntakeProblem, type IntakeState } from './payload';
import { LanguageSelect } from '../../components/LanguageSelect';
import { OfflineLine } from './OfflineLine';
import { QuestionCard } from './QuestionCard';
import { sendOutcome, type LinkEnd } from './sendOutcome';
import { useStepFocus } from './useStepFocus';

export function IntakePage({ token }: { token: string }): JSX.Element {
  return (
    <TokenLayout load={() => api.getFormContext(token)} deps={[token]} professionalOf={(context) => context.professional}>
      {(context) => <Intake context={context} target={{ token, link: 'booking' }} />}
    </TokenLayout>
  );
}

/** The form is one step: the browser's Back leaves it. */
const sameForm = (): boolean => true;

function problemId(problem: IntakeProblem): string {
  switch (problem.field) {
    case 'question':
      return `q-${problem.key}`;
    case 'minorName':
      return 'minor-name';
  }
}

/** Where the sealed answers go: a booking's link, or a form link and the id sealed with them (FORMS-B). */
export interface IntakeTarget {
  readonly token: string;
  readonly link: 'booking' | 'form';
  readonly linkId?: string;
}

export function Intake({ context, target }: { context: FormContext; target: IntakeTarget }): JSX.Element {
  const { t, locale } = useI18n();
  const token = target.token;
  const pro = context.professional;
  const [state, setState] = useState<IntakeState>(EMPTY_INTAKE);
  const [redo, setRedo] = useState(false);
  const [showErrors, setShowErrors] = useState(false);
  const [busy, setBusy] = useState(false);
  const [failure, setFailure] = useState<ApiError | null>(null);
  const [sealFailed, setSealFailed] = useState(false);
  const [refused, setRefused] = useState(false);
  const problemRef = useBringIntoView(sealFailed || refused || failure);
  const [done, setDone] = useState(false);
  // FORMS-B: the link took another answer meanwhile (one per link).
  const [answered, setAnswered] = useState(false);
  const [ended, setEnded] = useState<LinkEnd | null>(null);
  // G7: her consent, signed after the health form (or left for later with Back to my appointment).
  const [consentDone, setConsentDone] = useState(false);
  const envelope = useRef<SealedEnvelope | null>(null);
  // The key the answers are sealed to: the page's, or her new one after a rotation (WEB-09).
  const [inboxKey, setInboxKey] = useState<InboxKey | null>(context.inboxKey);
  const steps = useFormHistory({
    first: 'form',
    same: sameForm,
    hasAnswers: hasIntakeAnswers(state),
    onLeave: () => {
      setState(EMPTY_INTAKE);
      envelope.current = null;
    },
  });
  const signConsent = done && target.link === 'booking' && !consentDone ? context.consent : undefined;
  useStepFocus(ended === null ? 'form' : 'ended');
  // The form link's own end pages and the consent step name the tab themselves.
  useDocumentTitle(answered || ended !== null || signConsent !== undefined || (done && target.link === 'form') ? null : done ? t('cl4.thanks') : t('cl4.title'));

  const questions = context.intake.questions;
  const problems = intakeProblems(state, questions);
  const set = (change: Partial<IntakeState>): void => {
    // A changed answer makes a sealed envelope stale: seal again from what is on the screen.
    envelope.current = null;
    setState((current) => ({ ...current, ...change }));
  };

  if (!context.intake.available) {
    return (
      <Screen top={<header class="topbar"><ProHeader professional={pro} /></header>}>
        <FullNote title={t('cl4.closed.title')} text={t('cl4.closed.text', { name: pro.firstName })} back={token} />
      </Screen>
    );
  }

  if (answered) return <LinkAnswered professional={pro} />;
  if (done && target.link === 'form') return <LinkDone professional={pro} />;

  const leaving = <LeaveSheet asking={steps.asking} stay={steps.stay} leave={steps.leave} />;
  if (ended !== null) {
    return (
      <>
        <LinkEnded professional={pro} link={target.link} end={ended} answers={intakeLines(t, locale, pro.defaultLocale, questions, state)} />
        {leaving}
      </>
    );
  }

  if (signConsent !== undefined) {
    return <BookingConsentStep token={token} context={context} consent={signConsent} inboxKey={inboxKey ?? context.inboxKey} onDone={() => { setConsentDone(true); }} />;
  }

  if (done) {
    return (
      <Screen mist top={<header class="topbar"><ProHeader professional={pro} /></header>}>
        <div class="stack">
          <Seal />
          <Title>{t('cl4.thanks')}</Title>
          <p class="lead" data-testid="sealed-message">{t('cl4.sealed', { name: pro.firstName })}</p>
        </div>
        <LinkButton to={manageRoute(token)} testId="back-to-appointment">{t('cl4.back')}</LinkButton>
        <Footer />
      </Screen>
    );
  }

  if (context.intake.completedWithin12Months && !redo) {
    return (
      <Screen top={<header class="topbar"><ProHeader professional={pro} /></header>}>
        <div class="stack">
          <Title>{t('cl4.already.title')}</Title>
          <p class="lead" data-testid="already">{t('cl4.already.text', { name: pro.firstName })}</p>
        </div>
        <div class="stack-sm">
          <LinkButton to={manageRoute(token)}>{t('cl4.back')}</LinkButton>
          <Button variant="tertiary" onClick={() => { setRedo(true); }} testId="redo">{t('cl4.redo')}</Button>
        </div>
        <Footer />
      </Screen>
    );
  }

  const submit = async (): Promise<void> => {
    if (problems.length > 0) {
      setShowErrors(true);
      const first = problems[0];
      if (first !== undefined) window.setTimeout(() => { document.getElementById(problemId(first))?.focus(); }, 0);
      return;
    }
    setBusy(true);
    setFailure(null);
    setSealFailed(false);
    setRefused(false);
    try {
      await sealAndSend({
        token,
        ...(target.link === 'form' ? { link: 'form' as const } : {}),
        kind: 'intake',
        payload: () => buildIntakePayload(state, { context, localeId: locale, now: new Date(), ...(target.linkId === undefined ? {} : { linkId: target.linkId }) }),
        inboxKey,
        sealed: envelope.current,
        freshKey: () => currentInboxKey(pro.slug),
        keep: (sealed, key) => {
          envelope.current = sealed;
          setInboxKey(key);
        },
      });
      // Done: nothing she typed stays in memory.
      setState(EMPTY_INTAKE);
      setDone(true);
      steps.finish();
    } catch (error) {
      const outcome = sendOutcome(error, target.link);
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
          setState(EMPTY_INTAKE);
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

  const error = (problem: IntakeProblem['field'], text: string): string | undefined => (showErrors && problems.some((p) => p.field === problem) ? text : undefined);

  return (
    <>
    <Screen
      top={
        <header class="topbar">
          <ProHeader professional={pro} />
          {/* D224 (W1): a form link's first page offers her languages at the top; a booking's page has them on its home. */}
          {target.link === 'form' ? <LanguageSelect offered={pro.locales} /> : null}
        </header>
      }
      bar={<Button busy={busy} onClick={() => { void submit(); }} testId="submit-intake">{busy ? t('cl4.sealing') : t('cl4.submit', { name: pro.firstName })}</Button>}
    >
      <OfflineLine />
      <div>
        <Title>{t('cl4.title')}</Title>
        <p class="lead">{t('cl4.sub', { name: pro.firstName })}</p>
      </div>
      {target.link === 'form' ? (
        <StatusLine tone="success" icon="lock" testId="cl4-sealed-note">
          {t('cl10.sealedNote', { name: pro.firstName })}
        </StatusLine>
      ) : null}

      {visibleQuestions(questions, state.isForMinor).map((question) => (
        <QuestionCard
          key={question.key}
          question={question}
          value={state.answers[question.key]}
          pageDefault={pro.defaultLocale}
          showError={showErrors}
          onChange={(value) => {
            const others = Object.entries(state.answers).filter(([key]) => key !== question.key);
            set({ answers: Object.fromEntries(value === undefined ? others : [...others, [question.key, value]]) });
          }}
          detail={state.details[question.key] ?? ''}
          onDetailChange={(text) => { set({ details: { ...state.details, [question.key]: text } }); }}
        />
      ))}

      <fieldset class="question">
        <legend class="label">{t('cl4.minor.title')}</legend>
        <Segmented
          name="minor"
          legend={t('cl4.minor.title')}
          value={state.isForMinor ? 'yes' : 'no'}
          options={[{ value: 'no', label: t('common.no') }, { value: 'yes', label: t('common.yes') }]}
          onChange={(value) => { set({ isForMinor: value === 'yes' }); }}
          testId="minor"
        />
        {state.isForMinor ? (
          <div class="stack mt-md">
            <p class="meta">{t('cl4.minor.text')}</p>
            <TextField label={t('cl4.minor.name')} id="minor-name" value={state.minorName} onInput={(value) => { set({ minorName: value }); }} sensitive error={error('minorName', t('cl4.err.name'))} testId="minor-name" />
          </div>
        ) : null}
      </fieldset>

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
      {/* D125: one card says both what did not happen and why (the separate hint line under it repeated "try again"). */}
      {failure === null ? null : (
        <div ref={problemRef}>
          <ErrorNotice error={failure} title={t('cl4.err.send')} />
        </div>
      )}

      <p class="well well-icon">
        <Icon name="lock" />
        <span>
          {t('cl4.keyHelp', { name: pro.firstName })} <span data-testid="key-id">{t('cl4.keyId', { keyId: ltr((inboxKey ?? context.inboxKey).keyId) })}</span>
        </span>
      </p>
    </Screen>
    {leaving}
    </>
  );
}

function FullNote({ title, text, back }: { title: string; text: string; back: string }): JSX.Element {
  const { t } = useI18n();
  return (
    <div class="state">
      <Title>{title}</Title>
      <p class="lead">{text}</p>
      <LinkButton to={manageRoute(back)} variant="secondary">{t('cl4.back')}</LinkButton>
    </div>
  );
}
