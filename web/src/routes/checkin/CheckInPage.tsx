// Cl-5: the skin check-in after a visit (docs/10 section 5). One tap says how it feels; a note and a photo are
// optional. The answer, the note and the photo are sealed in her browser like the health form: nothing she says
// here is readable by the server. Leaving the page with any of them unsent asks first (app/formHistory.ts). The photo is re-encoded in a canvas (JPEG, at most 1.5 MB), which drops EXIF.

import type { JSX } from 'preact';
import { useRef, useState } from 'preact/hooks';

import { api } from '../../api/client';
import type { FormContext, InboxKey, SealedEnvelope } from '../../api/types';
import { useFormHistory } from '../../app/formHistory';
import { TokenLayout } from '../../app/TokenLayout';
import { manageRoute } from '../../app/router';
import type { Feeling } from '../../crypto/envelope';
import { currentInboxKey, sealAndSend } from '../../crypto/submit';
import { Button, LinkButton } from '../../components/Button';
import { Option, OptionList } from '../../components/Choices';
import { ErrorNotice, Notice, Seal } from '../../components/Feedback';
import { TextField } from '../../components/Field';
import { Icon } from '../../components/Icon';
import { Footer, ProHeader, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { LeaveSheet } from '../../components/LeaveSheet';
import { MessagePro } from '../../components/MessagePro';
import { whatsAppUrl } from '../../lib/whatsapp';
import { useI18n, type Translate } from '../../i18n';
import { ltr } from '../../lib/bidi';
import { reencodePhoto, type EncodedPhoto } from '../../lib/image';
import type { AnswerLine } from '../form/answerLines';
import { LinkEnded } from '../form/LinkEnded';
import { sendOutcome, type LinkEnd } from '../form/sendOutcome';
import { useStepFocus } from '../form/useStepFocus';

// CV-LK1 (D281): the fourth answer is "I want to talk to {name}". It travels as `reaction`, the code her app already
// reads as the answer that needs her (a reaction note and a check visit), so no answer can arrive as "All normal".
const FEELINGS: readonly { value: Feeling; key: string; tone: 'good' | 'okay' | 'irritated' | 'reaction' }[] = [
  { value: 'good', key: 'cl5.good', tone: 'good' },
  { value: 'okay', key: 'cl5.okay', tone: 'okay' },
  { value: 'irritated', key: 'cl5.irritated', tone: 'irritated' },
  { value: 'reaction', key: 'cl5.talk', tone: 'reaction' },
];

/** The check-in is one step: the browser's Back leaves it. */
const sameCheckIn = (): boolean => true;

export function CheckInPage({ token }: { token: string }): JSX.Element {
  return (
    <TokenLayout load={() => api.getFormContext(token)} deps={[token]} professionalOf={(context) => context.professional}>
      {(context) => <CheckIn token={token} context={context} />}
    </TokenLayout>
  );
}

/** What she wrote, as words, for the end of a link that closed meanwhile. */
function checkInLines(t: Translate, name: string, feeling: Feeling | null, note: string): AnswerLine[] {
  const chosen = FEELINGS.find((option) => option.value === feeling);
  const written = note.trim();
  return [
    ...(chosen === undefined ? [] : [{ key: 'feeling', question: t('cl5.title'), answer: t(chosen.key, { name }) }]),
    ...(written === '' ? [] : [{ key: 'note', question: t('cl5.anything'), answer: written }]),
  ];
}

function CheckIn({ token, context }: { token: string; context: FormContext }): JSX.Element {
  const { t } = useI18n();
  const pro = context.professional;
  const [feeling, setFeeling] = useState<Feeling | null>(null);
  const [note, setNote] = useState('');
  const [photo, setPhoto] = useState<EncodedPhoto | null>(null);
  const [photoError, setPhotoError] = useState(false);
  const [missing, setMissing] = useState(false);
  const [busy, setBusy] = useState(false);
  const [failure, setFailure] = useState<unknown>(null);
  const [sealFailed, setSealFailed] = useState(false);
  const [done, setDone] = useState<Feeling | null>(null);
  const [ended, setEnded] = useState<LinkEnd | null>(null);
  const envelope = useRef<SealedEnvelope | null>(null);
  // The key the answer is sealed to: the page's, or her new one after a rotation (WEB-09).
  const [inboxKey, setInboxKey] = useState<InboxKey | null>(context.inboxKey);
  const fileInput = useRef<HTMLInputElement>(null);
  const steps = useFormHistory({
    first: 'checkin',
    same: sameCheckIn,
    hasAnswers: feeling !== null || note.trim() !== '' || photo !== null,
    onLeave: () => {
      setFeeling(null);
      setNote('');
      setPhoto(null);
      envelope.current = null;
    },
  });
  useStepFocus(ended === null ? 'checkin' : 'ended');
  useDocumentTitle(ended !== null ? null : done === null ? t('cl5.title') : t('cl5.thanks', { name: context.client.firstName }));

  if (ended !== null) {
    return (
      <>
        <LinkEnded professional={pro} link="booking" end={ended} answers={checkInLines(t, pro.firstName, feeling, note)} />
        <LeaveSheet asking={steps.asking} stay={steps.stay} leave={steps.leave} />
      </>
    );
  }

  if (!context.checkIn.available) {
    return (
      <Screen top={<header class="topbar"><ProHeader professional={pro} /></header>}>
        <div class="state">
          <Title>{t('cl5.closed.title')}</Title>
          <p class="lead">{t('cl5.closed.text', { name: pro.firstName })}</p>
          <LinkButton to={manageRoute(token)} variant="secondary">{t('cl5.back')}</LinkButton>
        </div>
      </Screen>
    );
  }

  if (done !== null) {
    const care = done === 'irritated' || done === 'reaction';
    return (
      <Screen mist top={<header class="topbar"><ProHeader professional={pro} /></header>}>
        <div class="stack">
          <Seal />
          <Title>{t('cl5.thanks', { name: context.client.firstName })}</Title>
          <p class="lead" data-testid="checkin-reply">{care ? t('cl5.reply.care', { name: pro.firstName }) : t('cl5.reply.ok', { name: pro.firstName })}</p>
        </div>
        <LinkButton to={manageRoute(token)} testId="back-to-appointment">{t('cl5.back')}</LinkButton>
        <Footer />
      </Screen>
    );
  }

  const choose = async (file: File | undefined): Promise<void> => {
    if (file === undefined) return;
    setPhotoError(false);
    try {
      envelope.current = null;
      setPhoto(await reencodePhoto(file));
    } catch {
      setPhoto(null);
      setPhotoError(true);
    }
  };

  const send = async (): Promise<void> => {
    if (feeling === null) {
      setMissing(true);
      return;
    }
    setBusy(true);
    setFailure(null);
    setSealFailed(false);
    try {
      const trimmed = note.trim();
      await sealAndSend({
        token,
        kind: 'checkin',
        payload: () => ({
          schema: 1 as const,
          bookingId: context.bookingId,
          feeling,
          ...(trimmed === '' ? {} : { note: trimmed }),
          ...(photo === null ? {} : { photoJpeg: photo.base64 }),
          submittedAt: new Date().toISOString(),
        }),
        hasPhoto: photo !== null,
        inboxKey,
        sealed: envelope.current,
        freshKey: () => currentInboxKey(pro.slug),
        keep: (sealed, key) => {
          envelope.current = sealed;
          setInboxKey(key);
        },
      });
      setFeeling(null);
      setNote('');
      setPhoto(null);
      setDone(feeling);
      steps.finish();
    } catch (error) {
      const outcome = sendOutcome(error, 'booking');
      if (outcome.kind === 'key') setSealFailed(true);
      else if (outcome.kind === 'ended') {
        // Trying again cannot work: what happened, and what she wrote kept on the screen.
        setEnded(outcome.end);
        steps.end();
      } else setFailure(outcome.kind === 'retry' ? outcome.error : error);
    } finally {
      setBusy(false);
    }
  };

  const worried = feeling === 'irritated' || feeling === 'reaction';
  return (
    <>
    <Screen
      top={<header class="topbar"><ProHeader professional={pro} /></header>}
      bar={<Button busy={busy} onClick={() => { void send(); }} testId="send-checkin">{t('cl5.send', { name: pro.firstName })}</Button>}
    >
      <div>
        <Title>{t('cl5.title')}</Title>
        <p class="lead">{t('cl5.sub', { name: context.client.firstName, service: context.checkIn.serviceName ?? '' })}</p>
      </div>

      <fieldset>
        <legend class="sr-only">{t('cl5.title')}</legend>
        <div role="radiogroup" aria-label={t('cl5.title')}>
          <OptionList>
            {FEELINGS.map((option) => (
              <Option
                key={option.value}
                type="radio"
                name="feeling"
                value={option.value}
                checked={feeling === option.value}
                onChange={() => { setFeeling(option.value); setMissing(false); envelope.current = null; }}
                title={t(option.key, { name: pro.firstName })}
                testId={`feeling-${option.value}`}
              />
            ))}
          </OptionList>
        </div>
      </fieldset>
      {missing ? <Notice kind="warning" icon="alert" live="assertive" testId="feeling-missing">{t('cl5.err.pick')}</Notice> : null}

      {worried ? (
        <Notice kind="safety" icon="alert" live="polite" testId="worried">
          {t('cl5.worried', { name: pro.firstName })}
        </Notice>
      ) : null}

      <TextField label={t('cl5.anything')} optional value={note} onInput={(value) => { envelope.current = null; setNote(value); }} placeholder={t('cl5.notePlaceholder')} sensitive testId="checkin-note" />

      <div class="stack-sm">
        {photo === null ? null : (
          <div class="photo">
            <img src={photo.dataUrl} alt={t('cl5.photoAlt')} data-testid="photo-preview" />
          </div>
        )}
        <input
          ref={fileInput}
          class="sr-only"
          type="file"
          accept="image/*"
          id="photo-input"
          // The visible "Add a photo" button opens this picker; the input itself is out of the reading order.
          aria-hidden="true"
          tabIndex={-1}
          data-testid="photo-input"
          onChange={(event) => {
            void choose(event.currentTarget.files?.[0]);
            event.currentTarget.value = '';
          }}
        />
        <div class="row-flex">
          <Button variant="secondary" inline onClick={() => { fileInput.current?.click(); }} testId="add-photo">
            <Icon name="camera" />
            {photo === null ? t('cl5.addPhoto') : t('cl5.photoAdded')}
          </Button>
          {photo === null ? null : (
            <Button variant="tertiary" inline onClick={() => { envelope.current = null; setPhoto(null); }} testId="remove-photo">
              {t('cl5.removePhoto')}
            </Button>
          )}
        </div>
        {photoError ? <p class="field-error" role="alert"><Icon name="alert" /><span>{t('cl5.err.photo')}</span></p> : null}
      </div>

      {sealFailed ? (
        <div class="stack-sm">
          <Notice kind="warning" icon="alert" live="assertive" testId="seal-failed">{t('cl4.err.key', { name: pro.firstName })}</Notice>
          <MessagePro url={whatsAppUrl(pro.whatsappE164, t('wa.sealFailed', { name: pro.firstName }))} name={pro.firstName} variant="secondary" />
        </div>
      ) : null}
      <ErrorNotice error={failure} />

      <p class="well well-icon">
        <Icon name="lock" />
        <span>
          {t('cl5.sealNote', { name: pro.firstName })} <span data-testid="key-id">{t('cl4.keyId', { keyId: ltr((inboxKey ?? context.inboxKey).keyId) })}</span>
        </span>
      </p>
    </Screen>
    <LeaveSheet asking={steps.asking} stay={steps.stay} leave={steps.leave} />
    </>
  );
}
