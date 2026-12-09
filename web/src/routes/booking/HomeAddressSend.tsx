// D236: right after a home visit is booked (Bk-8, and Bk-10 for a request), the address she typed on Bk-2 is sealed in
// her browser (kind `address`, docs/06 section 3.4) and sent with the booking's personal link, like her photo
// (PhotoOffer). The server only ever holds the envelope; only the professional's iPhone opens it. It goes on its own,
// once per booking: a re-render or Back-then-Forward does not send it again. When it does not get through, the card
// says so and offers to try again (the same sealed bytes); if she leaves, the professional's app still knows the visit
// is at her home and can ask her for the address (AddressRequestReply).
//
// Also used by the reschedule page (Cl-9) when she changes the address with the new time.

import type { JSX } from 'preact';
import { useEffect, useRef, useState } from 'preact/hooks';

import type { InboxKey, SealedEnvelope } from '../../api/types';
import { addressLines, addressPayload, isEmptyAddress, type HomeAddress } from '../../app/booking/homeAddress';
import { currentInboxKey, sealAndSend } from '../../crypto/submit';
import { Button } from '../../components/Button';
import { Notice, StatusLine } from '../../components/Feedback';
import { useI18n, usePart } from '../../i18n';

interface HomeAddressSendProps {
  readonly slug: string;
  readonly firstName: string;
  /** Her business country: the address's country. */
  readonly country: string;
  /** Her key as the page knows it; null to ask her page for it first (the reschedule page has no profile). */
  readonly inboxKey: InboxKey | null;
  readonly manageToken: string;
  readonly bookingId: string;
  readonly address: HomeAddress;
  /** Changes the address of a booking that already has one: each change is its own send. */
  readonly sendKey?: string;
}

type Stage = 'sending' | 'sent' | 'failed';

/** What this page already sent, per booking (and change): memory only, so a re-render never sends twice. */
const sentAddresses = new Set<string>();

export function HomeAddressSend({ slug, firstName, country, inboxKey: pageKey, manageToken, bookingId, address, sendKey }: HomeAddressSendProps): JSX.Element | null {
  const { t: base } = useI18n();
  const t = usePart('home');
  const key = `${bookingId}:${sendKey ?? ''}`;
  const [stage, setStage] = useState<Stage>(() => (sentAddresses.has(key) ? 'sent' : 'sending'));
  const envelope = useRef<SealedEnvelope | null>(null);
  const inboxKey = useRef<InboxKey | null>(pageKey);
  const empty = isEmptyAddress(address);

  const send = async (): Promise<void> => {
    setStage('sending');
    try {
      await sealAndSend({
        token: manageToken,
        kind: 'address',
        payload: () => addressPayload(address, country, bookingId, new Date()),
        inboxKey: inboxKey.current,
        sealed: envelope.current,
        freshKey: () => currentInboxKey(slug),
        keep: (sealed, keyUsed) => {
          envelope.current = sealed;
          inboxKey.current = keyUsed;
        },
      });
      sentAddresses.add(key);
      setStage('sent');
    } catch {
      setStage('failed');
    }
  };

  useEffect(() => {
    if (empty || sentAddresses.has(key)) return;
    void send();
    // Once per booking (and change); the address is the one of that moment.
  }, [key]);

  if (empty) return null;
  return (
    <>
      <p data-testid="home-visit-address">
        {addressLines(address, country).map((line, index) => (
          <span key={index}>
            {index > 0 ? <br /> : null}
            <bdi>{line}</bdi>
          </span>
        ))}
      </p>
      {t === null ? null : stage === 'failed' ? (
        <div class="stack-sm">
          <Notice kind="warning" icon="alert" live="assertive" testId="address-not-sent">
            {t('addr.notSent', { name: firstName })}
          </Notice>
          <Button variant="secondary" inline onClick={() => { void send(); }} testId="address-retry">
            {base('common.retry')}
          </Button>
        </div>
      ) : (
        <StatusLine icon="lock" live="polite" testId={stage === 'sent' ? 'address-sent' : 'address-sending'}>
          {t('addr.sealed', { name: firstName })}
        </StatusLine>
      )}
    </>
  );
}
