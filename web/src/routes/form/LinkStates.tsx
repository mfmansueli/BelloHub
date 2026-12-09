// The ends of a form link (FORMS-B), shared by her own form and the health form: sent, already answered, and a link
// that is gone or expired. No appointment is behind a form link, so nothing here points to one: the honest last step
// is "you can close this page".

import type { JSX } from 'preact';

import type { ProfessionalLite } from '../../api/types';
import { FullState, Seal } from '../../components/Feedback';
import { ProHeader, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { useI18n } from '../../i18n';
import { whatsAppUrl } from '../../lib/whatsapp';
import { BackToChat } from './BackToChat';

function Top({ professional }: { professional: ProfessionalLite }): JSX.Element {
  return (
    <header class="topbar">
      <ProHeader professional={professional} />
    </header>
  );
}

/**
 * Sent: the answers (or the signed consent) left this device sealed, and only she can open them. The way back to the
 * chat she came from is the next step when she has WhatsApp (refino canvas item 6).
 */
export function LinkDone({ professional, kind = 'form' }: { professional: ProfessionalLite; kind?: 'form' | 'consent' }): JSX.Element {
  const { t } = useI18n();
  const title = kind === 'consent' ? t('cl11.done.title') : t('cl10.done.title');
  useDocumentTitle(title);
  return (
    <Screen mist top={<Top professional={professional} />} bar={whatsAppUrl(professional.whatsappE164, '') === null ? undefined : <BackToChat professional={professional} />} footer>
      <div class="stack" data-testid="form-link-done">
        <Seal />
        <Title>{title}</Title>
        <p class="lead" data-testid="sealed-message">
          {kind === 'consent' ? t('cl11.done.text', { name: professional.firstName }) : t('cl10.done.text', { name: professional.firstName })}
        </p>
        <p class="meta">{t('cl10.close')}</p>
      </div>
    </Screen>
  );
}

/**
 * One answer per link (W8b): a second visit, or a second device, finds the first answer already with her. A consent
 * says it was signed, a form that it was answered; there is nothing to do again either way.
 */
export function LinkAnswered({ professional, kind = 'form' }: { professional: ProfessionalLite; kind?: 'form' | 'consent' }): JSX.Element {
  const { t } = useI18n();
  const title = kind === 'consent' ? t('cl11.answered.title') : t('cl10.answered.title');
  useDocumentTitle(title);
  return (
    <Screen top={<Top professional={professional} />} footer>
      <div class="state" data-testid="form-link-answered">
        <Title>{title}</Title>
        <p class="lead">{kind === 'consent' ? t('cl11.answered.text', { name: professional.firstName }) : t('cl10.answered.text', { name: professional.firstName })}</p>
        <p class="meta">{t('cl10.close')}</p>
      </div>
    </Screen>
  );
}

/** A link she cancelled (or one that never existed) and one past its 30 days. The page knows nobody's name here. */
export function LinkGone({ code }: { code: 'notFound' | 'expired' }): JSX.Element {
  const { t } = useI18n();
  return code === 'expired' ? (
    <FullState title={t('state.expired.title')} text={t('cl10.expired.text')} testId="form-link-expired" />
  ) : (
    <FullState title={t('cl10.gone.title')} text={t('cl10.gone.text')} testId="form-link-gone" />
  );
}
