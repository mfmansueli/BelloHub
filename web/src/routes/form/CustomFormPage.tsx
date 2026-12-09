// Cl-10: her own form through a form link (FORMS-B), one question per step. D232 (W1, W2a, W5, W6a): the first page
// is the first question, with who asks, how long it takes, the privacy line and the language above it (no separate
// intro); each step asks one question with its part ("Part 2 of 3 · Her heading"), the progress and whether it is
// required; a signature opens its own full screen (SignatureScreen). The review ("Check your answers", grouped by part)
// shows only when her form has more than one part; a shorter form sends from its last question. "Send" seals the
// answers in this browser with her inbox key (docs/06 section 3) and only the envelope leaves.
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
  FIRST,
  buildFormPayload,
  detailsKey,
  firstProblem,
  hasDrafts,
  hasReview,
  headingsOf,
  isRequest,
  minutesFor,
  nextStep,
  partOf,
  partsOf,
  previousStep,
  problemOf,
  requestProblem,
  sameStep,
  sendsHere,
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
import { SignatureScreen } from './consent/SignatureScreen';
import { EMPTY_SIGN, SignatureStep, signMissing as lackOf, type SignDraft } from './SignatureStep';
import { LanguageSelect } from '../../components/LanguageSelect';
import { OfflineLine } from './OfflineLine';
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
  const parts = partsOf(whole);
  const review = hasReview(whole);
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
    first: FIRST,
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
  useStepFocus(ended !== null ? 'ended' : step.kind === 'review' ? 'review' : `${step.kind}${String(step.index)}`);
  // Back at the review, by its button or the browser's: the change is over.
  useEffect(() => {
    if (step.kind === 'review') setReturning(false);
  }, [step]);
  useDocumentTitle(done || answered || ended !== null || step.kind === 'sign' ? null : step.kind === 'review' ? t('cl10.review.title') : form.title);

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

  const first = step.kind === 'question' && step.index === 0 && !returning;
  const top = (
    <header class="topbar">
      <ProHeader professional={pro} />
      {first ? <LanguageSelect offered={pro.locales} /> : null}
    </header>
  );

  const go = (next: Step): void => {
    setProblemAt(null);
    setSignMissing(null);
    steps.move(next);
  };

  /**
   * A signature step: the drawing (or the typed name) as a PNG and the words' hash, kept when she continues. Returns
   * every signature with this one (null when it stops her), so a send right after it does not wait for a render.
   */
  const sign = async (question: PublicFormQuestion): Promise<Signatures | null> => {
    const draft = signDrafts[question.id] ?? EMPTY_SIGN;
    const name = draft.name.trim();
    const png = draft.typed ? (name === '' ? null : typedSignaturePng(name)) : inkLength(draft.strokes) >= MIN_INK ? signaturePng(draft.strokes) : null;
    envelope.current = null;
    if (name === '' || png === null) {
      const without = Object.fromEntries(Object.entries(signatures).filter(([id]) => id !== question.id));
      setSignatures(without);
      if (!question.isRequired && name === '' && draft.strokes.length === 0) return without;
      setSignMissing(name === '' ? 'name' : 'signature');
      setProblemAt(step.kind === 'question' ? step.index : null);
      return null;
    }
    const textHash = await textHashOf(question.text);
    const all = { ...signatures, [question.id]: { name, png, textHash } };
    setSignatures(all);
    return all;
  };

  const setDraft = (id: string, value: string | readonly string[]): void => {
    // A changed answer makes a sealed envelope stale: seal again from what is on the screen.
    envelope.current = null;
    setDrafts((current) => ({ ...current, [id]: value }));
  };

  /** "Continue", or "Send" on the last question of a form with no review. */
  const proceed = async (): Promise<void> => {
    if (step.kind === 'question') {
      const question = form.questions[step.index];
      let signed: Signatures | undefined;
      if (question?.kind === 'signature') {
        const all = await sign(question);
        if (all === null) return;
        signed = all;
      } else {
        const stopped = question === undefined ? false : isRequest(question) ? requestProblem(question, pickedCount(question, items.picked)) !== null : problemOf(question, drafts[question.id], locale) !== null;
        if (question !== undefined && stopped) {
          setProblemAt(step.index);
          return;
        }
      }
      if (sendsHere(step, total, review)) {
        void send(undefined, signed);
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

  /**
   * "Send", or "Try again" on one photo or file (`only`): the items not sent yet go first, one by one, then the answer.
   * `signed`: the signatures as they are after a signature step that sends at once (no render in between).
   */
  const send = async (only?: readonly string[], signed: Signatures = signatures): Promise<void> => {
    const blocked = firstProblem(form, drafts, locale, signed) ?? firstRequestProblem(form, items.picked);
    if (blocked !== null) {
      setReturning(review);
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
        payload: () => buildFormPayload(form, drafts, { linkId: link.linkId, localeId: locale, now: new Date(), items: refs, signatures: signed, ...(authorizedAt === null || refs.length === 0 ? {} : { authorizedAt }) }),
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

  // What comes with "Send", on the review or on the last question when there is none: the permission for photos and
  // files, each one's sending, the privacy line and what went wrong.
  const sending = (
    <>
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
    </>
  );

  if (step.kind === 'sign') {
    const question = form.questions[step.index];
    const draft = question === undefined ? EMPTY_SIGN : (signDrafts[question.id] ?? EMPTY_SIGN);
    const toQuestion = (): void => {
      go({ kind: 'question', index: step.index });
    };
    return (
      <>
        <SignatureScreen
          value={{ strokes: draft.strokes, typed: draft.typed }}
          name={draft.name}
          onCancel={toQuestion}
          onDone={(value) => {
            envelope.current = null;
            if (question !== undefined) setSignDrafts((current) => ({ ...current, [question.id]: { ...draft, strokes: value.strokes, typed: value.typed } }));
            toQuestion();
          }}
        />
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
        <OfflineLine />
        <Title>{t('cl10.review.title')}</Title>
        <div class="stack" data-testid="cl10-review">
          {parts.map((part, at) => (
            <section key={part.indexes[0]} class="stack-sm" aria-labelledby={`cl10-part-${String(at)}`} data-testid={`cl10-review-part-${String(at)}`}>
              <h2 class="section" id={`cl10-part-${String(at)}`}>
                {part.title === undefined ? t('cl10.part', { current: at + 1, total: parts.length }) : <bdi dir="auto">{part.title}</bdi>}
              </h2>
              <ul class="card card-flush list">
                {part.indexes.map((index) => {
                  const question = form.questions[index];
                  if (question === undefined) return null;
                  return (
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
                  );
                })}
              </ul>
            </section>
          ))}
        </div>
        {sending}
        {sealedNote}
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
  const part = partOf(parts, step.index);
  const signing = question.kind === 'signature';
  const sendNow = sendsHere(step, total, review) && !returning;
  // W5: a required signature dims "Continue" until the name and the signature are there, and one line says which.
  const signDraft = signDrafts[question.id] ?? EMPTY_SIGN;
  const signLack = signing && question.isRequired ? lackOf(signDraft) : null;
  const lackText = signLack === null ? null : t('cl11.missing', { list: t(signLack === 'name' ? 'cl11.missing.name' : 'cl11.missing.signature') });
  return (
    <>
    <Screen
      top={top}
      mist={first}
      bar={
        <>
          <Button
            busy={sendNow && busy}
            disabled={lackText !== null}
            onDisabledPress={() => {
              setSignMissing(signLack);
              setProblemAt(step.index);
              window.requestAnimationFrame(focusFirstInvalid);
            }}
            onClick={() => { void proceed(); }}
            describedBy={lackText === null ? undefined : 'cl10-missing'}
            testId={sendNow ? 'cl10-send' : 'cl10-continue'}
          >
            {sendNow ? t('cl10.send') : t('common.continue')}
          </Button>
          {lackText === null ? null : <p class="bar-note" id="cl10-missing" data-testid="cl10-missing">{lackText}</p>}
          {step.index > 0 || returning ? <Button variant="tertiary" disabled={busy} onClick={back} testId="cl10-back">{t('common.back')}</Button> : null}
        </>
      }
      footer={first || sendNow}
    >
      <OfflineLine />
      {first ? (
        <div class="stack-sm" data-testid="cl10-intro">
          <p class="section"><bdi dir="auto">{form.title}</bdi></p>
          {form.details.trim() === '' ? null : <p class="lead pre-line"><bdi dir="auto">{form.details}</bdi></p>}
          <p class="meta" data-testid="cl10-length">
            {t('cl10.minutes', { count: minutesFor(whole) })} · {parts.length > 1 ? t('cl10.parts', { count: parts.length }) : t('cl10.questions', { count: total })}
          </p>
          <VisitLine startsAt={link.visit?.startsAt} timeZone={link.visit?.timeZone} />
          {sealedNote}
        </div>
      ) : null}
      <div>
        <div class="progress" aria-hidden="true" data-testid="cl10-progress">
          {form.questions.map((item, index) => (
            <i key={item.id} class={index <= step.index ? 'on' : ''} />
          ))}
        </div>
        {part === null ? null : (
          <p class="eyebrow mt-md" data-testid="cl10-part">
            {t('cl10.part', { current: part.number, total: part.total })}
            {part.title === undefined ? null : <> · <bdi dir="auto">{part.title}</bdi></>}
          </p>
        )}
        <p class={part === null ? 'meta mt-md' : 'meta'} data-testid="cl10-step">
          {t('cl10.step', { current: step.index + 1, total })} · {question.isRequired ? t('cl10.required') : t('cl10.optional')}
        </p>
        {part !== null || headings.section === undefined ? (part !== null && headings.subsection !== undefined ? (
          <p class="eyebrow" data-testid="cl10-section"><bdi dir="auto">{headings.subsection}</bdi></p>
        ) : null) : (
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
          draft={signDraft}
          onDraft={(next) => {
            envelope.current = null;
            setSignDrafts((current) => ({ ...current, [question.id]: next }));
          }}
          onSign={() => {
            setProblemAt(null);
            setSignMissing(null);
            steps.move({ kind: 'sign', index: step.index });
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
      {sendNow ? sending : null}
      {sendNow && !first ? sealedNote : null}
    </Screen>
    {leaving}
    </>
  );
}
