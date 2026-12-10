// D227 (forms plan P3, canvas F5b): her consent as her own document. The client reads it exactly as it is, page by
// page, as the pictures her app drew (no phone or browser needs a PDF viewer, D224). When she asks for initials, each
// page ends with "Initial this page": a toggle (aria-pressed) that keeps when she initialled it; a second tap takes it
// back. The pages load one after the other from the link (`getConsentPage`); one that fails offers "Try again" and
// never blocks the others. Nothing here stores or sends anything.

import type { JSX } from 'preact';
import { useEffect, useRef, useState } from 'preact/hooks';

import type { ConsentDocument } from '../../../api/types';
import { Button, buttonClass } from '../../../components/Button';
import { Icon } from '../../../components/Icon';
import { useI18n } from '../../../i18n';

interface Props {
  readonly document: ConsentDocument;
  readonly asksInitials: boolean;
  /** The pages she initialled, with when. */
  readonly initials: Readonly<Record<number, string>>;
  readonly onInitial: (page: number) => void;
  /** Her pages failed the "Sign" check: the first one left is marked for the focus to land on. */
  readonly showMissing: boolean;
  readonly loadPage: (page: number) => Promise<string>;
}

type PageState = { readonly data: string } | 'loading' | 'failed';

export function ConsentDocumentPages({ document, asksInitials, initials, onInitial, showMissing, loadPage }: Props): JSX.Element {
  const { t } = useI18n();
  const total = document.pages.length;
  const [pages, setPages] = useState<readonly PageState[]>(() => document.pages.map(() => 'loading'));
  const [round, setRound] = useState(0);
  // What is on screen, read by the loader so a page already shown is never fetched twice; "Try again" (round) runs it.
  const shown = useRef(pages);
  shown.current = pages;

  useEffect(() => {
    // Set off when the pages leave or load again; an object, so a page that arrives late is dropped.
    const run = { live: true };
    void (async () => {
      for (let index = 0; index < total; index += 1) {
        if (shown.current[index] !== 'loading') continue;
        let next: PageState;
        try {
          next = { data: await loadPage(index) };
        } catch {
          next = 'failed';
        }
        if (!run.live) return;
        setPages((current) => current.map((state, at) => (at === index ? next : state)));
      }
    })();
    return () => {
      run.live = false;
    };
  }, [round, total, loadPage]);

  const retry = (index: number): void => {
    setPages((current) => current.map((state, at) => (at === index ? 'loading' : state)));
    setRound((value) => value + 1);
  };
  const firstMissing = document.pages.findIndex((_, index) => initials[index] === undefined);

  return (
    <div class="stack" data-testid="cl11-pages">
      {document.pages.map((page, index) => {
        const state = pages[index] ?? 'loading';
        const label = t('cl11.page', { n: index + 1, total });
        const done = initials[index] !== undefined;
        return (
          <figure class="card card-flush consent-page" key={page.sha256 + String(index)} data-testid={`cl11-page-${String(index)}`}>
            {typeof state === 'object' ? (
              <img src={`data:image/jpeg;base64,${state.data}`} width={page.width} height={page.height} alt={label} />
            ) : state === 'failed' ? (
              <div class="consent-page-gap" style={{ aspectRatio: `${String(page.width)} / ${String(page.height)}` }}>
                <Button variant="link" onClick={() => { retry(index); }} testId={`cl11-page-retry-${String(index)}`}>
                  {t('common.retry')}
                  <span class="sr-only"> {label}</span>
                </Button>
              </div>
            ) : (
              <div class="consent-page-gap skeleton" role="img" aria-label={label} aria-busy="true" style={{ aspectRatio: `${String(page.width)} / ${String(page.height)}` }} />
            )}
            <figcaption class="consent-page-foot">
              <span class="meta" aria-hidden="true">{label}</span>
              {asksInitials ? (
                <button
                  type="button"
                  class={buttonClass('secondary', true, 'initial-button')}
                  aria-pressed={done}
                  aria-invalid={showMissing && index === firstMissing ? 'true' : undefined}
                  onClick={() => {
                    onInitial(index);
                  }}
                  data-testid={`cl11-initial-${String(index)}`}
                >
                  {done ? <Icon name="check" /> : null}
                  <span>{t('cl11.initial')}</span>
                  <span class="sr-only"> {label}</span>
                </button>
              ) : null}
            </figcaption>
          </figure>
        );
      })}
    </div>
  );
}
