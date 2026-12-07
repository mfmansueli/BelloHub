// F3: on a computer, the consent page offers to move to a phone (D191): a QR code of this very page, so the phone's
// camera opens it where the finger signature and the front camera work best. The code is drawn here (lib/qr.ts), dark
// modules on a light ground in every theme (a scanner needs that), and the address is written under it too.

import type { JSX } from 'preact';
import { useMemo } from 'preact/hooks';

import { useT } from '../../../i18n';
import { qrModules, qrPath } from '../../../lib/qr';

const QUIET = 4;

export function PhoneHandoff({ url }: { url: string }): JSX.Element | null {
  const t = useT();
  const modules = useMemo(() => {
    try {
      return qrModules(url);
    } catch {
      return null;
    }
  }, [url]);
  if (modules === null) return null;
  const side = modules.length + QUIET * 2;
  return (
    <section class="card stack-sm handoff" aria-labelledby="cl11-phone-title" data-testid="cl11-phone">
      <h2 class="strong" id="cl11-phone-title">{t('cl11.phone.title')}</h2>
      <p class="meta">{t('cl11.phone.text')}</p>
      <svg class="qr" viewBox={`0 0 ${String(side)} ${String(side)}`} role="img" aria-label={t('cl11.phone.alt')} data-testid="cl11-qr" shape-rendering="crispEdges">
        <rect class="qr-paper" width={side} height={side} />
        <path class="qr-ink" d={qrPath(modules, QUIET)} />
      </svg>
      <span class="link-url" dir="ltr">{url}</span>
    </section>
  );
}
