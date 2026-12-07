// F3, a file request on the client's page (photos canvas, item 2): her words for what file to send, the files added so
// far (name and size, a way to remove each) and "Add a file". A PDF goes as it is; a picture is re-encoded like a photo,
// so its location and camera data never leave. Each file at most 10 MB. In memory only; sealed one by one after "Send".

import type { JSX } from 'preact';
import { useRef, useState } from 'preact/hooks';

import { useFormatter } from '../../../app/context';
import { Button } from '../../../components/Button';
import { Icon } from '../../../components/Icon';
import { newItemId } from '../../../crypto/envelope';
import { useT } from '../../../i18n';
import { PhotoError, fileBase64, shrinkPhoto } from '../../../lib/image';
import { FILE_ACCEPT, FILE_COUNT, clampCount, fileProblem, fileRoom, fileVerdict, sizeText, takeRoom } from './requestRules';
import type { FileRequest, PickedFile } from './types';

interface Props {
  readonly request: FileRequest;
  readonly files: readonly PickedFile[];
  readonly onChange: (files: readonly PickedFile[]) => void;
  readonly showError: boolean;
  /** Files already sent sealed: they are with her now, so they cannot be removed here. */
  readonly sent?: ReadonlySet<string> | undefined;
}

type Notice = { readonly kind: 'type' | 'size' | 'unreadable'; readonly name: string } | { readonly kind: 'full'; readonly count: number };

export function FileStep({ request, files, onChange, showError, sent }: Props): JSX.Element {
  const t = useT();
  const format = useFormatter();
  const input = useRef<HTMLInputElement>(null);
  const [working, setWorking] = useState(false);
  const [notice, setNotice] = useState<Notice | null>(null);
  const most = clampCount(request.count, FILE_COUNT);
  const room = fileRoom(request, files);

  const add = async (chosen: readonly File[]): Promise<void> => {
    if (chosen.length === 0) return;
    const { taken, left } = takeRoom(chosen, room);
    setNotice(left > 0 ? { kind: 'full', count: most } : null);
    setWorking(true);
    const added: PickedFile[] = [];
    try {
      for (const file of taken) {
        const verdict = fileVerdict(file);
        if ('refused' in verdict) {
          setNotice({ kind: verdict.refused, name: file.name });
          continue;
        }
        try {
          if (verdict.kind === 'pdf') {
            added.push({ id: newItemId(), requestId: request.id, name: file.name, kind: 'pdf', mime: 'application/pdf', base64: await fileBase64(file), bytes: file.size });
          } else {
            const shrunk = await shrinkPhoto(file);
            added.push({ id: newItemId(), requestId: request.id, name: file.name, kind: 'image', mime: 'image/jpeg', base64: shrunk.base64, bytes: shrunk.bytes, dataUrl: shrunk.dataUrl });
          }
        } catch (error) {
          setNotice({ kind: error instanceof PhotoError && error.reason === 'tooBig' ? 'size' : 'unreadable', name: file.name });
        }
      }
    } finally {
      setWorking(false);
      if (added.length > 0) onChange([...files, ...added]);
    }
  };

  const remove = (id: string): void => {
    setNotice(null);
    onChange(files.filter((item) => item.id !== id));
    window.requestAnimationFrame(() => {
      document.getElementById(`req-file-add-${request.id}`)?.focus();
    });
  };

  const noticeText = (() => {
    if (notice === null) return null;
    switch (notice.kind) {
      case 'full':
        return t('cl10.req.file.full', { count: notice.count });
      case 'type':
        return t('cl10.req.file.type', { file: notice.name });
      case 'size':
        return t('cl10.req.file.size', { file: notice.name });
      case 'unreadable':
        return t('cl10.req.file.unreadable', { file: notice.name });
    }
  })();

  return (
    <div class="stack" data-testid={`req-file-${request.id}`}>
      {request.details.trim() === '' ? null : (
        <p class="lead">
          <bdi dir="auto">{request.details}</bdi>
        </p>
      )}
      {files.length === 0 ? null : (
        <ul class="card card-flush list" aria-label={t('cl10.req.file.list')}>
          {files.map((item, index) => (
            <li key={item.id} class="list-row" data-testid={`req-file-row-${String(index)}`}>
              {item.dataUrl === undefined ? (
                <span class="upload-thumb upload-thumb-doc" aria-hidden="true">
                  <Icon name="doc" />
                </span>
              ) : (
                <img class="upload-thumb" src={item.dataUrl} alt="" width="44" height="44" />
              )}
              <div class="grow">
                <bdi dir="auto" class="upload-name">{item.name}</bdi>
                <span class="meta">{sizeText(item.bytes, format.tag)}</span>
              </div>
              {sent?.has(item.id) === true ? null : (
              <button
                type="button"
                class="icon-btn"
                aria-label={t('cl10.req.file.remove', { file: item.name })}
                data-testid={`req-file-remove-${String(index)}`}
                onClick={() => {
                  remove(item.id);
                }}
              >
                <Icon name="trash" />
              </button>
              )}
            </li>
          ))}
        </ul>
      )}
      {room > 0 ? (
        <Button variant="secondary" id={`req-file-add-${request.id}`} busy={working} onClick={() => input.current?.click()} testId="req-file-add">
          <Icon name="doc" />
          {t('cl10.req.file.add')}
        </Button>
      ) : null}
      <input
        ref={input}
        class="sr-only"
        type="file"
        accept={FILE_ACCEPT}
        multiple={room > 1}
        aria-hidden="true"
        tabIndex={-1}
        data-testid="req-file-input"
        onChange={(event) => {
          const chosen = Array.from(event.currentTarget.files ?? []);
          event.currentTarget.value = '';
          void add(chosen);
        }}
      />
      <p class="meta" data-testid="req-file-accepts">
        {t('cl10.req.file.accepts', { count: most })}
      </p>
      {noticeText === null ? null : (
        <p class="field-error" role="alert" data-testid="req-file-notice">
          <Icon name="alert" />
          <span>{noticeText}</span>
        </p>
      )}
      {showError && fileProblem(request, files) !== null ? (
        <p class="field-error" role="alert" data-testid="req-file-error">
          <Icon name="alert" />
          <span>{t('cl10.req.file.missing')}</span>
        </p>
      ) : null}
    </div>
  );
}
