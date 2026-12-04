// D177: after she booked, the confirmation (Bk-8, and Bk-10 for a request) may offer to send a photo of herself, so
// the professional knows her face in the calendar. It is optional and comes only after the booking is done, so it
// never costs a booking. Not shown when her professional's app already has her photo (`f=1` on the link) or a photo
// went from this device before (lib/photoAsk.ts).
//
// The picture is the centre square at 400 px, re-encoded as a JPEG in a canvas (no EXIF, no location, lib/image.ts),
// shown in a circle, then sealed in her browser like the health form (kind `avatar`, docs/06 section 3.4) and sent
// with the booking's personal link. Only the professional's iPhone can open it. It lives in memory only: a retry
// sends the same sealed bytes, never stored.

import type { JSX } from 'preact';
import { useEffect, useRef, useState } from 'preact/hooks';

import { ApiError } from '../../api/errors';
import type { InboxKey, SealedEnvelope } from '../../api/types';
import { currentInboxKey, sealAndSend } from '../../crypto/submit';
import { Button } from '../../components/Button';
import { Notice, useErrorText } from '../../components/Feedback';
import { Icon } from '../../components/Icon';
import { useI18n } from '../../i18n';
import { PhotoError, squarePhoto, type EncodedPhoto } from '../../lib/image';
import { rememberPhotoSent, shouldAskForPhoto } from '../../lib/photoAsk';

interface PhotoOfferProps {
  /** Her page's address (where "sent" is remembered) and first name. */
  readonly slug: string;
  readonly firstName: string;
  /** The key her page publishes; replaced by her current one if she rotated it meanwhile (WEB-09). */
  readonly inboxKey: InboxKey;
  /** The booking just made: its personal link sends the photo, its id goes inside the sealed payload. */
  readonly manageToken: string;
  readonly bookingId: string;
}

type Stage =
  | { readonly kind: 'checking' }
  | { readonly kind: 'ask' }
  | { readonly kind: 'preview'; readonly photo: EncodedPhoto }
  | { readonly kind: 'sent'; readonly photo: EncodedPhoto }
  | { readonly kind: 'closed' };

const TITLE_ID = 'photo-offer-title';

export function PhotoOffer({ slug, firstName, inboxKey: pageKey, manageToken, bookingId }: PhotoOfferProps): JSX.Element | null {
  const { t } = useI18n();
  const errorText = useErrorText();
  const [stage, setStage] = useState<Stage>({ kind: 'checking' });
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<unknown>(null);
  const [inboxKey, setInboxKey] = useState<InboxKey | null>(pageKey);
  const envelope = useRef<SealedEnvelope | null>(null);
  const fileInput = useRef<HTMLInputElement>(null);
  const title = useRef<HTMLHeadingElement>(null);
  // Focus follows her to the new state of the card, never on the first showing (the screen's title has it then).
  const moved = useRef(false);

  useEffect(() => {
    let current = true;
    void shouldAskForPhoto(slug).then((ask) => {
      if (current) setStage(ask ? { kind: 'ask' } : { kind: 'closed' });
    });
    return () => {
      current = false;
    };
  }, [slug]);

  useEffect(() => {
    if (!moved.current) return;
    moved.current = false;
    if (stage.kind === 'closed') document.getElementById('page-title')?.focus();
    else title.current?.focus();
  }, [stage]);

  if (stage.kind === 'checking' || stage.kind === 'closed') return null;

  const go = (next: Stage): void => {
    moved.current = true;
    setStage(next);
  };

  const choose = async (file: File | undefined): Promise<void> => {
    if (file === undefined) return;
    setError(null);
    try {
      const photo = await squarePhoto(file);
      envelope.current = null;
      go({ kind: 'preview', photo });
    } catch (caught) {
      setError(caught instanceof PhotoError ? caught : new PhotoError('unreadable'));
    }
  };

  const send = async (photo: EncodedPhoto): Promise<void> => {
    setBusy(true);
    setError(null);
    try {
      await sealAndSend({
        token: manageToken,
        kind: 'avatar',
        payload: () => ({ schema: 1 as const, bookingId, photoJpeg: photo.base64, submittedAt: new Date().toISOString() }),
        hasPhoto: true,
        inboxKey,
        sealed: envelope.current,
        freshKey: () => currentInboxKey(slug),
        keep: (sealed, key) => {
          envelope.current = sealed;
          setInboxKey(key);
        },
      });
      await rememberPhotoSent(slug);
      go({ kind: 'sent', photo });
    } catch (caught) {
      setError(caught);
    } finally {
      setBusy(false);
    }
  };

  const message = (caught: unknown): string => {
    if (caught instanceof PhotoError) return t(caught.reason === 'tooBig' ? 'photo.err.tooBig' : 'photo.err.unreadable');
    if (caught instanceof ApiError && caught.code === 'tooLarge') return t('photo.err.tooBig');
    return errorText(caught);
  };

  const pick = (): void => {
    fileInput.current?.click();
  };

  const picker = (
    <input
      ref={fileInput}
      class="sr-only"
      type="file"
      accept="image/*"
      // The visible button opens this picker; on a phone it offers the camera and the photo library. The input itself
      // is out of the reading order.
      aria-hidden="true"
      tabIndex={-1}
      data-testid="photo-offer-input"
      onChange={(event) => {
        void choose(event.currentTarget.files?.[0]);
        event.currentTarget.value = '';
      }}
    />
  );

  const problem =
    error === null ? null : (
      <Notice kind="warning" icon="alert" live="assertive" testId="photo-offer-error">
        {message(error)}
      </Notice>
    );

  if (stage.kind === 'sent') {
    return (
      <section class="card photo-offer photo-offer-sent" aria-labelledby={TITLE_ID} data-testid="photo-offer-sent">
        <span class="photo-offer-mini">
          <img src={stage.photo.dataUrl} alt="" width="44" height="44" />
        </span>
        <div class="grow" role="status">
          <h2 id={TITLE_ID} ref={title} class="strong" tabIndex={-1}>
            {t('photo.sent.title', { name: firstName })}
          </h2>
          <p class="meta">{t('photo.sent.text', { name: firstName })}</p>
        </div>
      </section>
    );
  }

  if (stage.kind === 'preview') {
    return (
      <section class="card photo-offer" aria-labelledby={TITLE_ID} data-testid="photo-offer-preview">
        <h2 id={TITLE_ID} ref={title} class="strong" tabIndex={-1}>
          {t('photo.preview.title')}
        </h2>
        <span class="photo-offer-ring">
          <img src={stage.photo.dataUrl} alt={t('photo.preview.alt', { name: firstName })} width="160" height="160" data-testid="photo-offer-image" />
        </span>
        <p class="meta">{t('photo.preview.text', { name: firstName })}</p>
        {problem}
        <Button variant="secondary" busy={busy} onClick={() => { void send(stage.photo); }} testId="photo-offer-use">
          {t('photo.preview.use')}
        </Button>
        <Button variant="tertiary" disabled={busy} onClick={pick} testId="photo-offer-other">
          {t('photo.preview.other')}
        </Button>
        {picker}
      </section>
    );
  }

  return (
    <section class="card photo-offer" aria-labelledby={TITLE_ID} data-testid="photo-offer">
      <span class="photo-offer-silhouette" aria-hidden="true">
        <Icon name="user" />
      </span>
      <h2 id={TITLE_ID} ref={title} class="strong" tabIndex={-1}>
        {t('photo.ask.title')}
      </h2>
      <p class="meta">{t('photo.ask.text', { name: firstName })}</p>
      {problem}
      <Button variant="secondary" onClick={pick} testId="photo-offer-choose">
        <Icon name="camera" />
        {t('photo.ask.choose')}
      </Button>
      <Button variant="tertiary" onClick={() => { go({ kind: 'closed' }); }} testId="photo-offer-later">
        {t('photo.ask.later')}
      </Button>
      {picker}
    </section>
  );
}
