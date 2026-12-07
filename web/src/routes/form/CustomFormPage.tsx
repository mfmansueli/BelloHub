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
import { ErrorNotice, Notice, StatusLine } from '../../components/Feedback';
import { ProHeader, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { LeaveSheet } from '../../components/LeaveSheet';
import { MessagePro } from '../../components/MessagePro';
import { useI18n } from '../../i18n';
import { focusFirstInvalid } from '../../lib/focusInvalid';
import { useBringIntoView } from '../../lib/useBringIntoView';
import { whatsAppUrl } from '../../lib/whatsapp';
import { answerText, customLines } from './answerLines';
import { Answer } from './CustomAnswer';
import {
  INTRO,
  buildFormPayload,
  detailsKey,
  firstProblem,
  hasDrafts,
  headingsOf,
  isRequest,
  minutesFor,
  nextStep,
  previousStep,
  problemOf,
  requestProblem,
  sameStep,
  signatureProblem,
  stepQuestions,
  textHashOf,
  textLimit,
  type Drafts,
  type Signatures,
  type Step,
} from './customForm';
import { inkLength, MIN_INK } from './consent/consentRules';
import { signaturePng, typedSignaturePng } from './consent/signatureImage';
import { EMPTY_SIGN, SignatureStep, type SignDraft } from './SignatureStep';
import { AuthorizationBox } from './requests/AuthorizationBox';
import { FileStep } from './requests/FileStep';
import { fileRequestOf, firstRequestProblem, photoRequestOf, pickedCount } from './requests/formRequests';
import { PhotoStep } from './requests/PhotoStep';
import { UploadList } from './requests/UploadList';
import { useFormItems } from './requests/useFormItems';
import { VisitLine } from './VisitLine';
import { LinkEnded } from './LinkEnded';
import { LinkAnswered, LinkDone } from './LinkStates';
import { sendOutcome, type LinkEnd, type SendOutcome } from './sendOutcome';
import { useStepFocus } from './useStepFocus';

interface Props {
  readonly token: string;
  readonly link: FormLinkContext;
  readonly form: PublicForm;
}

export function CustomFormPage({ token, link, form: whole }: Props): JSX.Element {
  const { t, locale } = useI18n();
  const pro = link.professional;
  // One step per question she answers; her section headings show above the questions under them (C1).
  const form = stepQuestions(whole);
  const total = form.questions.length;
  const [drafts, setDrafts] = useState<Drafts>({});
  // C5: what she filled in on each signature step, and the signatures made from it when she continued.
  const [signDrafts, setSignDrafts] = useState<Readonly<Record<string, SignDraft>>>({});
  const [signatures, setSignatures] = useState<Signatures>({});
  const [signMissing, setSignMissing] = useState<'name' | 'signature' | null>(null);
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
  // D188: her photos and files, each sealed on its own before the answer; a change makes a sealed answer stale.
  const items = useFormItems(token, link, form, () => {
    envelope.current = null;
  });
  // C3: when she ticked the authorization box (null: not ticked); "Send" was pressed with it empty.
  const [authorizedAt, setAuthorizedAt] = useState<Date | null>(null);
  const [authTried, setAuthTried] = useState(false);
  const hasItems = items.entries.length > 0;
  // The key the answers are sealed to: the link's, or her new one after a rotation (WEB-09).
  const [inboxKey, setInboxKey] = useState<InboxKey | null>(link.inboxKey);
  const steps = useFormHistory<Step>({
    first: INTRO,
    same: sameStep,
    hasAnswers: hasDrafts(drafts) || hasItems || Object.keys(signDrafts).length > 0,
    onLeave: () => {
      setDrafts({});
      setSignDrafts({});
      setSignatures({});
      items.clear();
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
  if (done) return <LinkDone professional={pro} kind="form" />;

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
    setSignMissing(null);
    steps.move(next);
  };

  /** A signature step: the drawing (or the typed name) as a PNG and the words' hash, kept when she continues. */
  const sign = async (question: PublicFormQuestion): Promise<boolean> => {
    const draft = signDrafts[question.id] ?? EMPTY_SIGN;
    const name = draft.name.trim();
    const png = draft.typed ? (name === '' ? null : typedSignaturePng(name)) : inkLength(draft.strokes) >= MIN_INK ? signaturePng(draft.strokes) : null;
    envelope.current = null;
    if (name === '' || png === null) {
      setSignatures((current) => Object.fromEntries(Object.entries(current).filter(([id]) => id !== question.id)));
      if (!question.isRequired && name === '' && draft.strokes.length === 0) return true;
      setSignMissing(name === '' ? 'name' : 'signature');
      setProblemAt(step.kind === 'question' ? step.index : null);
      return false;
    }
    const textHash = await textHashOf(question.text);
    setSignatures((current) => ({ ...current, [question.id]: { name, png, textHash } }));
    return true;
  };

  const setDraft = (id: string, value: string | readonly string[]): void => {
    // A changed answer makes a sealed envelope stale: seal again from what is on the screen.
    envelope.current = null;
    setDrafts((current) => ({ ...current, [id]: value }));
  };

  const proceed = async (): Promise<void> => {
    if (step.kind === 'question') {
      const question = form.questions[step.index];
      if (question?.kind === 'signature') {
        if (await sign(question)) go(nextStep(step, total, returning));
        return;
      }
      const stopped = question === undefined ? false : isRequest(question) ? requestProblem(question, pickedCount(question, items.picked)) !== null : problemOf(question, drafts[question.id], locale) !== null;
      if (question !== undefined && stopped) {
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

  /** What a failed send means for her: try again, the key, a refusal, already answered, or the link ended. */
  const settle = (outcome: SendOutcome): void => {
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
  };

  /** "Send", or "Try again" on one photo or file (`only`): the items not sent yet go first, one by one, then the answer. */
  const send = async (only?: readonly string[]): Promise<void> => {
    const blocked = firstProblem(form, drafts, locale, signatures) ?? firstRequestProblem(form, items.picked);
    if (blocked !== null) {
      setReturning(true);
      go({ kind: 'question', index: blocked });
      setProblemAt(blocked);
      return;
    }
    if (hasItems && authorizedAt === null) {
      setAuthTried(true);
      window.requestAnimationFrame(focusFirstInvalid);
      return;
    }
    setBusy(true);
    setFailure(null);
    setSealFailed(false);
    setRefused(false);
    try {
      if (hasItems) {
        const round = await items.upload(only);
        if (!round.done) {
          if (round.outcome !== null) settle(round.outcome);
          return;
        }
      }
      const refs = items.refs() ?? [];
      await sealAndSend({
        token,
        link: 'form',
        kind: 'form',
        payload: () => buildFormPayload(form, drafts, { linkId: link.linkId, localeId: locale, now: new Date(), items: refs, signatures, ...(authorizedAt === null || refs.length === 0 ? {} : { authorizedAt }) }),
        inboxKey,
        sealed: envelope.current,
        freshKey: () => currentInboxKey(pro.slug),
        keep: (sealed, key) => {
          envelope.current = sealed;
          setInboxKey(key);
        },
      });
      // Done: nothing she typed, drew or picked stays in memory.
      setDrafts({});
      setSignDrafts({});
      setSignatures({});
      items.clear();
      setDone(true);
      steps.finish();
    } catch (error) {
      settle(sendOutcome(error, 'form'));
    } finally {
      setBusy(false);
    }
  };

  // A request reads as how many photos or files she added; the others as her answer.
  const reviewText = (question: PublicFormQuestion): string => {
    if (question.kind === 'signature') {
      const signature = signatures[question.id];
      return signature === undefined ? t('cl10.notAnswered') : t('cl10.signed', { name: signature.name });
    }
    if (!isRequest(question)) {
      const answer = answerText(t, locale, question, drafts[question.id]);
      const details = question.asksDetails === true ? (drafts[detailsKey(question.id)] ?? '') : '';
      const extra = typeof details === 'string' ? details.trim() : '';
      if (answer === null) return extra === '' ? t('cl10.notAnswered') : extra;
      return extra === '' ? answer : `${answer} · ${extra}`;
    }
    const count = pickedCount(question, items.picked);
    if (count === 0) return t('cl10.notAnswered');
    return t(question.kind === 'photo' ? 'cl10.req.review.photos' : 'cl10.req.review.files', { count });
  };

  const sealedNote = (
    <StatusLine tone="success" icon="lock" testId="cl10-sealed-note">
      {t('cl10.sealedNote', { name: pro.firstName })}
    </StatusLine>
  );

  if (step.kind === 'intro') {
    return (
      <>
      <Screen mist top={top} bar={<Button onClick={() => { void proceed(); }} testId="cl10-start">{t('cl10.start')}</Button>} footer>
        <div data-testid="cl10-intro">
          <Title><bdi dir="auto">{form.title}</bdi></Title>
          {form.details.trim() === '' ? null : <p class="lead pre-line"><bdi dir="auto">{form.details}</bdi></p>}
          <p class="meta mt-sm" data-testid="cl10-length">
            {t('cl10.questions', { count: total })} · {t('cl10.minutes', { count: minutesFor(whole) })}
          </p>
        </div>
        <VisitLine startsAt={link.visit?.startsAt} timeZone={link.visit?.timeZone} />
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
                <b class="review-answer" dir="auto" data-testid={`cl10-review-answer-${String(index)}`}>{reviewText(question)}</b>
              </div>
              <Button variant="link" disabled={busy} onClick={() => { change(index); }} testId={`cl10-change-${String(index)}`}>
                {t('cl10.change')}
                <span class="sr-only"> <bdi dir="auto">{question.text}</bdi></span>
              </Button>
            </li>
          ))}
        </ul>
        {hasItems && Object.keys(items.uploads).length === 0 ? (
          <AuthorizationBox
            name={pro.firstName}
            checked={authorizedAt !== null}
            onChange={(checked) => {
              envelope.current = null;
              setAuthorizedAt(checked ? new Date() : null);
            }}
            showError={authTried}
          />
        ) : null}
        {Object.keys(items.uploads).length === 0 ? null : (
          <UploadList
            rows={items.entries.map((entry) => ({ id: entry.id, label: entry.kind === 'photo' ? t('cl10.req.photo.alt', { number: entry.index + 1 }) : entry.file.name, thumb: entry.kind === 'photo' ? entry.photo.dataUrl : entry.file.dataUrl }))}
            uploads={items.uploads}
            onRetry={(id) => {
              void send([id]);
            }}
            name={pro.firstName}
            busy={busy}
          />
        )}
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
  const problem = problemAt === step.index ? (problemOf(question, draft, locale) ?? signatureProblem(question, signatures[question.id])) : null;
  const headings = headingsOf(whole, question.id);
  const signing = question.kind === 'signature';
  return (
    <>
    <Screen
      top={top}
      bar={
        <>
          <Button onClick={() => { void proceed(); }} testId="cl10-continue">{t('common.continue')}</Button>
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
        {headings.section === undefined ? null : (
          <p class="eyebrow" data-testid="cl10-section">
            <bdi dir="auto">{headings.section}</bdi>
            {headings.subsection === undefined ? null : <> · <bdi dir="auto">{headings.subsection}</bdi></>}
          </p>
        )}
        <Title>{signing ? t('cl10.sign.title') : <bdi dir="auto">{question.text}</bdi>}</Title>
      </div>
      {question.kind === 'photo' ? (
        <PhotoStep key={question.id} request={photoRequestOf(question)} photos={items.picked.photos[question.id] ?? []} onChange={(photos) => { items.setPhotos(question.id, photos); }} showError={problemAt === step.index} sent={items.sent} />
      ) : question.kind === 'file' ? (
        <FileStep key={question.id} request={fileRequestOf(question)} files={items.picked.files[question.id] ?? []} onChange={(files) => { items.setFiles(question.id, files); }} showError={problemAt === step.index} sent={items.sent} />
      ) : signing ? (
        <SignatureStep
          key={question.id}
          text={question.text}
          draft={signDrafts[question.id] ?? EMPTY_SIGN}
          onDraft={(next) => {
            envelope.current = null;
            setSignDrafts((current) => ({ ...current, [question.id]: next }));
          }}
          missing={problemAt === step.index ? signMissing : null}
        />
      ) : (
        <Answer
          key={question.id}
          question={question}
          draft={draft}
          problem={problem}
          maxLength={textLimit(form)}
          onChange={(value) => {
            setDraft(question.id, value);
          }}
          details={typeof drafts[detailsKey(question.id)] === 'string' ? (drafts[detailsKey(question.id)] as string) : ''}
          onDetails={(value) => {
            setDraft(detailsKey(question.id), value);
          }}
        />
      )}
    </Screen>
    {leaving}
    </>
  );
}
