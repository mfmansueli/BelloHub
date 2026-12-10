// P9 (W7f, W7g, D255): "Download my copy (PDF)" on the signed page. The copy is made here, on her device, from what
// she just signed and is still in this page's memory: the consent's words (or its pages), the boxes she ticked, her
// name, her signature and the date. The browser's print screen turns it into a PDF ("Save as PDF"), which draws
// every script the page can show; nothing is sent or stored, and Bello Hub never has a copy.

import { render, type JSX } from 'preact';
import { useEffect, useMemo, useState } from 'preact/hooks';

import type { ProfessionalLite, PublicConsent } from '../../../api/types';
import { useFormatter } from '../../../app/context';
import { useAsync } from '../../../app/useAsync';
import { Button } from '../../../components/Button';
import { usePart } from '../../../i18n';
import type { ConsentState } from '../payload';

export interface SignedCopy {
  readonly state: ConsentState;
  readonly signedAt: Date;
}

interface Props {
  readonly professional: ProfessionalLite;
  readonly consent: PublicConsent;
  readonly copy: SignedCopy;
  readonly loadPage: (page: number) => Promise<string>;
}

/** The lines of the copy, in the page's words: pure, so the content is testable without a printer. */
export interface CopyLines {
  readonly title: string;
  readonly from: string;
  readonly text: string;
  readonly ticks: readonly string[];
  readonly signedBy: string;
  readonly foot: string;
}

export function ConsentCopy({ professional, consent, copy, loadPage }: Props): JSX.Element | null {
  // The part's words read the page's own too (cl11.agree), through the one function.
  const t = usePart('forms');
  const format = useFormatter();
  const pageCount = consent.document?.pages.length ?? 0;
  // Her document's pages, once: the same link, the same pages the consent page showed.
  const { state: pages } = useAsync(
    () => Promise.all(Array.from({ length: pageCount }, (_, page) => loadPage(page))),
    [pageCount, loadPage],
  );
  const lines = useMemo((): CopyLines | null => {
    if (t === null) return null;
    const at = copy.signedAt;
    const date = new Intl.DateTimeFormat(format.tag, { year: 'numeric', month: 'long', day: 'numeric' }).format(at);
    const ticks = [copy.state.isForMinor ? t('cl11.agreeGuardian') : t('cl11.agree')];
    if (consent.imageUse !== undefined && copy.state.imageUse === true) ticks.push(consent.imageUse);
    if (consent.asksInitials === true) ticks.push(t('flink.copy.initials'));
    return {
      title: consent.title,
      from: professional.businessName ?? professional.displayName,
      text: consent.text,
      ticks,
      signedBy: t('flink.copy.signedBy', { name: copy.state.signedName.trim(), date, time: format.timeOnDevice(at.getTime()) }),
      foot: t('flink.copy.footer'),
    };
  }, [copy, consent, professional, format, t]);
  const [host] = useState(() => document.createElement('div'));

  // The copy lives beside the page in <body> (hidden on screen), so on paper it can be the only thing printed.
  useEffect(() => {
    if (lines === null) return undefined;
    host.className = 'print-copy';
    host.setAttribute('aria-hidden', 'true');
    host.dataset['testid'] = 'consent-copy';
    document.body.appendChild(host);
    const images = pages.status === 'ready' ? pages.data : [];
    render(<CopySheet lines={lines} pages={images} signaturePng={copy.state.signaturePng} />, host);
    return () => {
      render(null, host);
      host.remove();
    };
  }, [host, lines, pages, copy]);

  if (t === null || lines === null) return null;
  return (
    <div class="stack-sm">
      <Button variant="secondary" busy={pages.status === 'loading'} onClick={() => { window.print(); }} testId="consent-copy-save">
        {t('flink.copy.save')}
      </Button>
      <p class="meta">{t('flink.copy.hint')}</p>
    </div>
  );
}

function CopySheet({ lines, pages, signaturePng }: { lines: CopyLines; pages: readonly string[]; signaturePng: string | undefined }): JSX.Element {
  return (
    <>
      <h1>{lines.title}</h1>
      <p>{lines.from}</p>
      {lines.text === '' ? null : <div class="print-text">{lines.text}</div>}
      {pages.map((data, index) => <img key={index} src={`data:image/jpeg;base64,${data}`} alt="" />)}
      {lines.ticks.map((tick) => <p key={tick}>☑ {tick}</p>)}
      {signaturePng === undefined ? null : <img class="print-signature" src={`data:image/png;base64,${signaturePng}`} alt="" />}
      <p>{lines.signedBy}</p>
      <p class="print-foot">{lines.foot}</p>
    </>
  );
}
