// D232 (W8d): no internet while she fills in a form link. What she wrote stays on this page (in its memory only: never
// in the browser's storage, docs/06), so the line asks her to keep the page open and carry on; it goes as soon as the
// connection is back, and "Send" works again. A send that fails meanwhile keeps everything for "Try again".

import type { JSX } from 'preact';

import { Notice } from '../../components/Feedback';
import { useT } from '../../i18n';
import { useOnline } from '../../lib/useOnline';

export function OfflineLine(): JSX.Element | null {
  const t = useT();
  const online = useOnline();
  if (online) return null;
  return (
    <Notice kind="warning" icon="alert" live="polite" testId="form-offline">
      {t('cl10.offline')}
    </Notice>
  );
}
