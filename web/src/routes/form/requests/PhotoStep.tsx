// F3, a photo request on the client's page (photos canvas, item 2): her words for what to photograph, the page's tip
// when she switched tips on, the photos taken or chosen so far with a way to remove each, one tile to take or choose
// more, and the count. Each photo is made smaller in this browser and loses its location and camera data before it is
// kept (lib/image.ts shrinkPhoto); the photos live in memory only, and they leave sealed, one by one, after "Send".

import type { JSX } from 'preact';
import { useRef, useState } from 'preact/hooks';

import { newItemId } from '../../../crypto/envelope';
import { StatusLine } from '../../../components/Feedback';
import { Icon } from '../../../components/Icon';
import { useT } from '../../../i18n';
import { PhotoError, shrinkPhoto } from '../../../lib/image';
import { PHOTO_COUNT, clampCount, photoProblem, photoRoom, takeRoom } from './requestRules';
import type { PhotoRequest, PickedPhoto } from './types';

interface Props {
  readonly request: PhotoRequest;
  readonly photos: readonly PickedPhoto[];
  readonly onChange: (photos: readonly PickedPhoto[]) => void;
  /** "Continue" or "Send" was pressed with this request not done. */
  readonly showError: boolean;
  /** Photos already sent sealed: they are with her now, so they cannot be removed here. */
  readonly sent?: ReadonlySet<string> | undefined;
}

type Notice = 'unreadable' | 'tooBig' | 'full';

export function PhotoStep({ request, photos, onChange, showError, sent }: Props): JSX.Element {
  const t = useT();
  const input = useRef<HTMLInputElement>(null);
  const [working, setWorking] = useState(false);
  const [notice, setNotice] = useState<{ kind: Notice; count: number } | null>(null);
  const wanted = clampCount(request.count, PHOTO_COUNT);
  const room = photoRoom(request, photos);
  const missing = showError && photoProblem(request, photos) !== null ? 1 : 0;

  const add = async (files: readonly File[]): Promise<void> => {
    if (files.length === 0) return;
    const { taken, left } = takeRoom(files, room);
    setNotice(left > 0 ? { kind: 'full', count: wanted } : null);
    setWorking(true);
    const added: PickedPhoto[] = [];
    try {
      for (const file of taken) {
        try {
          const shrunk = await shrinkPhoto(file);
          added.push({ id: newItemId(), requestId: request.id, dataUrl: shrunk.dataUrl, base64: shrunk.base64, width: shrunk.width, height: shrunk.height, bytes: shrunk.bytes });
        } catch (error) {
          setNotice({ kind: error instanceof PhotoError && error.reason === 'tooBig' ? 'tooBig' : 'unreadable', count: wanted });
        }
      }
    } finally {
      setWorking(false);
      if (added.length > 0) onChange([...photos, ...added]);
    }
  };

  const remove = (id: string): void => {
    setNotice(null);
    onChange(photos.filter((photo) => photo.id !== id));
    // The tile to add takes the place of what was removed: focus goes there, never to the page's top.
    window.requestAnimationFrame(() => {
      document.getElementById(`req-photo-add-${request.id}`)?.focus();
    });
  };

  const noticeText =
    notice === null ? null : notice.kind === 'full' ? t('cl10.req.photo.full', { count: notice.count }) : t(notice.kind === 'tooBig' ? 'photo.err.tooBig' : 'photo.err.unreadable');

  return (
    <div class="stack" data-testid={`req-photo-${request.id}`}>
      {request.details.trim() === '' ? null : (
        <p class="lead" data-testid="req-photo-details">
          <bdi dir="auto">{request.details}</bdi>
        </p>
      )}
      {request.labels.length === 0 ? null : (
        <ol class="req-labels" data-testid="req-photo-labels">
          {request.labels.map((label, index) => (
            <li key={String(index)}>
              <bdi dir="auto">{label}</bdi>
            </li>
          ))}
        </ol>
      )}
      {request.showTips ? (
        <div class="well well-icon" data-testid="req-photo-tip">
          <Icon name="sparkle" />
          <span>{t('cl10.req.photo.tip')}</span>
        </div>
      ) : null}
      <ul class="req-grid" aria-label={t('cl10.req.photo.list')}>
        {photos.map((photo, index) => (
          <li key={photo.id} class="req-thumb">
            <img src={photo.dataUrl} alt={request.labels[index] ?? t('cl10.req.photo.alt', { number: index + 1 })} data-testid={`req-photo-image-${String(index)}`} />
            {sent?.has(photo.id) === true ? null : (
            <button
              type="button"
              class="icon-btn req-remove"
              aria-label={t('cl10.req.photo.remove', { number: index + 1 })}
              data-testid={`req-photo-remove-${String(index)}`}
              onClick={() => {
                remove(photo.id);
              }}
            >
              <Icon name="trash" />
            </button>
            )}
          </li>
        ))}
        {room > 0 ? (
          <li class="req-thumb">
            <button
              type="button"
              id={`req-photo-add-${request.id}`}
              class="req-add"
              aria-busy={working ? 'true' : undefined}
              data-testid="req-photo-add"
              onClick={() => {
                if (!working) input.current?.click();
              }}
            >
              {working ? <span class="spinner" aria-hidden="true" /> : <Icon name="camera" />}
              <span>{working ? t('cl10.req.photo.working') : t('cl10.req.photo.add')}</span>
            </button>
          </li>
        ) : null}
      </ul>
      <input
        ref={input}
        class="sr-only"
        type="file"
        accept="image/*"
        multiple={room > 1}
        // The tile opens this picker; on a phone it offers the camera and the photo library. The input itself is out of
        // the reading order.
        aria-hidden="true"
        tabIndex={-1}
        data-testid="req-photo-input"
        onChange={(event) => {
          const files = Array.from(event.currentTarget.files ?? []);
          event.currentTarget.value = '';
          void add(files);
        }}
      />
      <p class="meta" data-testid="req-photo-count" aria-live="polite">
        {t('cl10.req.photo.count', { current: photos.length, count: wanted })}
      </p>
      <StatusLine icon="lock">{t('cl10.req.photo.private')}</StatusLine>
      {noticeText === null ? null : (
        <p class="field-error" role="alert" data-testid="req-photo-notice">
          <Icon name="alert" />
          <span>{noticeText}</span>
        </p>
      )}
      {missing > 0 ? (
        <p class="field-error" role="alert" data-testid="req-photo-error">
          <Icon name="alert" />
          <span>{t('cl10.req.photo.missing', { count: missing })}</span>
        </p>
      ) : null}
    </div>
  );
}
