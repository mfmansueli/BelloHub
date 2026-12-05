// F3: the photos and files on their way, one row each (plan C4). Each row says sending, sent or not sent; a row that
// did not go has its own "Try again", so one failed photo never costs the others. Polite live region: a screen reader
// hears each change without losing its place.

import type { JSX } from 'preact';

import { Button } from '../../../components/Button';
import { Icon } from '../../../components/Icon';
import { useT } from '../../../i18n';
import { sentCount, type UploadStatus, type Uploads } from './uploadQueue';

const STATUS_KEYS: Readonly<Record<UploadStatus, string>> = {
  waiting: 'cl10.req.upload.waiting',
  sending: 'cl10.req.upload.sending',
  sent: 'cl10.req.upload.sent',
  failed: 'cl10.req.upload.failed',
};

export interface UploadRow {
  readonly id: string;
  /** Her file's name, or "Photo 2" for a photo. */
  readonly label: string;
  /** A small preview of a photo; none for a PDF. */
  readonly thumb?: string | undefined;
}

interface Props {
  readonly rows: readonly UploadRow[];
  readonly uploads: Uploads;
  readonly onRetry: (id: string) => void;
  /** Her professional's first name, for an item this page cannot send. */
  readonly name: string;
  /** True while a send is running: "Try again" waits for it. */
  readonly busy: boolean;
}

export function UploadList({ rows, uploads, onRetry, name, busy }: Props): JSX.Element {
  const t = useT();
  const ids = rows.map((row) => row.id);
  return (
    <section class="stack-sm" aria-labelledby="req-upload-title" data-testid="req-upload">
      <h2 class="strong" id="req-upload-title">{t('cl10.req.upload.title')}</h2>
      <p class="meta" role="status" data-testid="req-upload-progress">
        {t('cl10.req.upload.progress', { current: sentCount(ids, uploads), count: rows.length })}
      </p>
      <ul class="card card-flush list">
        {rows.map((row) => {
          const state = uploads[row.id] ?? { status: 'waiting' as const };
          return (
            <li key={row.id} class="list-row upload-row" data-testid={`req-upload-${row.id}`} data-status={state.status}>
              {row.thumb === undefined ? (
                <span class="upload-thumb upload-thumb-doc" aria-hidden="true">
                  <Icon name="doc" />
                </span>
              ) : (
                <img class="upload-thumb" src={row.thumb} alt="" width="44" height="44" />
              )}
              <div class="grow">
                <bdi class="upload-name" dir="auto">{row.label}</bdi>
                <span class={`upload-state upload-${state.status}`}>
                  {state.status === 'sent' ? <Icon name="check" /> : state.status === 'failed' ? <Icon name="alert" /> : null}
                  {t(STATUS_KEYS[state.status])}
                </span>
                {state.status === 'failed' && state.failure === 'final' ? <span class="meta">{t('cl10.req.upload.final', { name })}</span> : null}
              </div>
              {state.status === 'failed' && state.failure !== 'final' ? (
                <Button variant="link" disabled={busy} onClick={() => { onRetry(row.id); }} testId={`req-retry-${row.id}`}>
                  {t('common.retry')}
                  <span class="sr-only"> <bdi dir="auto">{row.label}</bdi></span>
                </Button>
              ) : null}
            </li>
          );
        })}
      </ul>
    </section>
  );
}
