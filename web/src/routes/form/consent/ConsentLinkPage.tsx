// F3, a consent by link (D188 G4, D191): the consent page, then her signature sealed in this browser with her inbox
// key (kind `consentSignature`, F1's payload) and sent as one envelope. A failed send keeps the same sealed bytes for
// the next try, so a retry is never a second signature; the ends of a link (already signed, cancelled, expired) are the
// form link's own.

import type { JSX } from 'preact';
import { useCallback, useRef, useState } from 'preact/hooks';

import { api } from '../../../api/client';
import type { ApiError } from '../../../api/errors';
import type { FormLinkContext, InboxKey, PublicConsent, SealedEnvelope } from '../../../api/types';
import { useFormHistory } from '../../../app/formHistory';
import { ErrorNotice, Notice } from '../../../components/Feedback';
import { LeaveSheet } from '../../../components/LeaveSheet';
import { MessagePro } from '../../../components/MessagePro';
import { currentInboxKey, sealAndSend } from '../../../crypto/submit';
import { useI18n } from '../../../i18n';
import { useBringIntoView } from '../../../lib/useBringIntoView';
import { whatsAppUrl } from '../../../lib/whatsapp';
import { LinkEnded } from '../LinkEnded';
import { LinkAnswered, LinkDone } from '../LinkStates';
import { buildConsentSignaturePayload, type ConsentState } from '../payload';
import { sendOutcome, type LinkEnd } from '../sendOutcome';
import { ConsentCopy, type SignedCopy } from './ConsentCopy';
import { ConsentPage } from './ConsentPage';
import type { ConsentStep } from './types';

interface Props {
  readonly token: string;
  readonly link: FormLinkContext;
  readonly consent: PublicConsent;
}

export function ConsentLinkPage({ token, link, consent }: Props): JSX.Element {
  const { t, locale } = useI18n();
  const pro = link.professional;
  const [busy, setBusy] = useState(false);
  const [failure, setFailure] = useState<ApiError | null>(null);
  const [sealFailed, setSealFailed] = useState(false);
  const [refused, setRefused] = useState(false);
  const [done, setDone] = useState(false);
  // P9 (W7f, D255): what she signed, kept in this page's memory only for her own copy; gone when the page closes.
  const [signed, setSigned] = useState<SignedCopy | null>(null);
  const [answered, setAnswered] = useState(false);
  const [ended, setEnded] = useState<LinkEnd | null>(null);
  const problemRef = useBringIntoView(sealFailed || refused || failure);
  // The envelope of the last try, with what it sealed: the same signature again sends the same bytes.
  const sealed = useRef<{ readonly of: string; envelope: SealedEnvelope | null } | null>(null);
  const [inboxKey, setInboxKey] = useState<InboxKey | null>(link.inboxKey);
  // Leaving with something written, drawn or taken asks first, as her own form does (app/formHistory.ts); leaving
  // anyway starts the page again, empty (a new key remounts the consent page and drops its draft).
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
  // D227: her document's pages, through this link only; one function for the page's life, so a page loads once.
  const loadPage = useCallback((page: number) => api.getConsentPage(token, page), [token]);
  const leaving = <LeaveSheet asking={steps.asking} stay={steps.stay} leave={steps.leave} />;

  if (answered) return <LinkAnswered professional={pro} kind="consent" />;
  if (done) {
    return (
      <LinkDone professional={pro} kind="consent">
        {signed === null ? null : <ConsentCopy professional={pro} consent={consent} copy={signed} loadPage={loadPage} />}
      </LinkDone>
    );
  }
  if (ended !== null) {
    return (
      <>
        <LinkEnded professional={pro} link="form" end={ended} answers={[]} />
        {leaving}
      </>
    );
  }

  const sign = async (state: ConsentState): Promise<void> => {
    const of = JSON.stringify(state);
    if (sealed.current?.of !== of) sealed.current = { of, envelope: null };
    const slot = sealed.current;
    const signedAt = new Date();
    setBusy(true);
    setFailure(null);
    setSealFailed(false);
    setRefused(false);
    try {
      await sealAndSend({
        token,
        link: 'form',
        kind: 'consentSignature',
        payload: () => buildConsentSignaturePayload(state, consent, { linkId: link.linkId, localeId: locale, now: signedAt }),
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
      setSigned({ state, signedAt });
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
          setDrafted(false);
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
        <ErrorNotice error={failure} />
        <p class="meta" data-testid="retry-hint">
          {t('cl4.err.send')}
        </p>
      </div>
    );

  return (
    <>
      <ConsentPage
        key={round}
        professional={pro}
        consent={consent}
        loadPage={loadPage}
        visit={link.visit}
        step={steps.step}
        onStep={steps.move}
        onReplace={steps.replace}
        languages
        busy={busy}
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
