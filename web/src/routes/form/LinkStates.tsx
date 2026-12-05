// The ends of a form link (FORMS-B), shared by her own form and the health form: sent, already answered, and a link
// that is gone or expired. No appointment is behind a form link, so nothing here points to one: the honest last step
// is "you can close this page".

import type { JSX } from 'preact';

import type { ProfessionalLite } from '../../api/types';
import { FullState, Seal } from '../../components/Feedback';
import { ProHeader, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { useI18n } from '../../i18n';

function Top({ professional }: { professional: ProfessionalLite }): JSX.Element {
  return (
    <header class="topbar">
      <ProHeader professional={professional} />
    </header>
  );
}

/** Sent: the answers left this device sealed, and only she can open them. */
export function LinkDone({ professional }: { professional: ProfessionalLite }): JSX.Element {
  const { t } = useI18n();
  useDocumentTitle(t('cl10.done.title'));
  return (
    <Screen mist top={<Top professional={professional} />} footer>
      <div class="stack" data-testid="form-link-done">
        <Seal />
        <Title>{t('cl10.done.title')}</Title>
        <p class="lead" data-testid="sealed-message">
          {t('cl10.done.text', { name: professional.firstName })}
        </p>
        <p class="meta">{t('cl10.close')}</p>
      </div>
    </Screen>
  );
}

/** One answer per link: a second visit, or a second device, finds the first answer already with her. */
export function LinkAnswered({ professional }: { professional: ProfessionalLite }): JSX.Element {
  const { t } = useI18n();
  useDocumentTitle(t('cl10.answered.title'));
  return (
    <Screen top={<Top professional={professional} />} footer>
      <div class="state" data-testid="form-link-answered">
        <Title>{t('cl10.answered.title')}</Title>
        <p class="lead">{t('cl10.answered.text', { name: professional.firstName })}</p>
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
