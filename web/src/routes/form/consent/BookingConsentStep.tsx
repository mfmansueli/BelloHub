// G7 (forms plan G7, D200): the consent her booking page asks for, right after the health form. The same consent page as
// a consent link (ConsentPage), sealed in this browser with her inbox key (kind `consentSignature`) and sent through
// the booking's own link, with the booking id inside instead of a link id. A failed send keeps the same sealed bytes
// for the next try, so a retry is never a second signature; a visit cancelled meanwhile ends like the health form.

import type { JSX } from 'preact';
import { useRef, useState } from 'preact/hooks';

import type { ApiError } from '../../../api/errors';
import type { FormContext, InboxKey, PublicConsent, SealedEnvelope } from '../../../api/types';
import { useFormHistory } from '../../../app/formHistory';
import { ErrorNotice, Notice, StatusLine } from '../../../components/Feedback';
import { LeaveSheet } from '../../../components/LeaveSheet';
import { MessagePro } from '../../../components/MessagePro';
import { currentInboxKey, sealAndSend } from '../../../crypto/submit';
import { useI18n } from '../../../i18n';
import { useBringIntoView } from '../../../lib/useBringIntoView';
import { whatsAppUrl } from '../../../lib/whatsapp';
import { LinkEnded } from '../LinkEnded';
import { buildConsentSignaturePayload, type ConsentState } from '../payload';
import { sendOutcome, type LinkEnd } from '../sendOutcome';
import { ConsentPage } from './ConsentPage';
import type { ConsentStep } from './types';

interface Props {
  readonly token: string;
  readonly context: FormContext;
  readonly consent: PublicConsent;
  /** The key the health form was just sealed to (her new one after a rotation). */
  readonly inboxKey: InboxKey;
  /** Signed and sent: the page shows its thanks. */
  readonly onDone: () => void;
}

export function BookingConsentStep({ token, context, consent, inboxKey: firstKey, onDone }: Props): JSX.Element {
  const { t, locale } = useI18n();
  const pro = context.professional;
  const [busy, setBusy] = useState(false);
  const [failure, setFailure] = useState<ApiError | null>(null);
  const [sealFailed, setSealFailed] = useState(false);
  const [refused, setRefused] = useState(false);
  const [ended, setEnded] = useState<LinkEnd | null>(null);
  const problemRef = useBringIntoView(sealFailed || refused || failure);
  const sealed = useRef<{ readonly of: string; envelope: SealedEnvelope | null } | null>(null);
  const [inboxKey, setInboxKey] = useState<InboxKey | null>(firstKey);
  const [drafted, setDrafted] = useState(false);
  const [round, setRound] = useState(0);
  const steps = useFormHistory<ConsentStep>({
    first: 'page',
    same: (a, b) => a === b,
    hasAnswers: drafted,
    onLeave: () => {
      setDrafted(false);
      sealed.current = null;
      setRound((value) => value + 1);
    },
  });
  const leaving = <LeaveSheet asking={steps.asking} stay={steps.stay} leave={steps.leave} />;

  if (ended !== null) {
    return (
      <>
        <LinkEnded professional={pro} link="booking" end={ended} answers={[]} />
        {leaving}
      </>
    );
  }

  const sign = async (state: ConsentState): Promise<void> => {
    const of = JSON.stringify(state);
    if (sealed.current?.of !== of) sealed.current = { of, envelope: null };
    const slot = sealed.current;
    setBusy(true);
    setFailure(null);
    setSealFailed(false);
    setRefused(false);
    try {
      await sealAndSend({
        token,
        kind: 'consentSignature',
        payload: () => buildConsentSignaturePayload(state, consent, { bookingId: context.bookingId, localeId: locale, now: new Date() }),
        hasPhoto: true,
        inboxKey,
        sealed: slot.envelope,
        freshKey: () => currentInboxKey(pro.slug),
        keep: (envelope, key) => {
          slot.envelope = envelope;
          setInboxKey(key);
        },
      });
      sealed.current = null;
      setDrafted(false);
      steps.finish();
      onDone();
    } catch (error) {
      const outcome = sendOutcome(error, 'booking');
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
          setDrafted(false);
          steps.finish();
          onDone();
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

  const message = <MessagePro url={whatsAppUrl(pro.whatsappE164, t('wa.sealFailed', { name: pro.firstName }))} name={pro.firstName} variant="secondary" />;
  const problem =
    sealFailed || refused ? (
      <div class="stack-sm" ref={problemRef}>
        <Notice kind="warning" icon="alert" live="assertive" testId={sealFailed ? 'seal-failed' : 'send-refused'}>
          {sealFailed ? t('cl4.err.key', { name: pro.firstName }) : t('cl10.err.refused', { name: pro.firstName })}
        </Notice>
        {message}
      </div>
    ) : failure === null ? null : (
      <div class="stack-sm" ref={problemRef}>
        <ErrorNotice error={failure} title={t('cl4.err.send')} />
      </div>
    );

  return (
    <>
      <ConsentPage
        key={round}
        professional={pro}
        consent={consent}
        step={steps.step}
        onStep={steps.move}
        onReplace={steps.replace}
        busy={busy}
        lead={
          <StatusLine tone="success" icon="check" testId="cl4-consent-next">
            {t('cl4.consentNext', { name: pro.firstName })}
          </StatusLine>
        }
        problem={problem}
        onSign={(state) => {
          void sign(state);
        }}
        onDraft={setDrafted}
      />
      {leaving}
    </>
  );
}
