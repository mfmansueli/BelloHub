// The ends of a form link (FORMS-B), shared by her own form and the health form: sent, already answered, and a link
// that is gone or expired. No appointment is behind a form link, so nothing here points to one: the honest last step
// is "you can close this page".

import type { JSX } from 'preact';

import { api } from '../../api/client';
import type { ProfessionalLite } from '../../api/types';
import { useAsync } from '../../app/useAsync';
import { FullState, Seal, SkeletonScreen } from '../../components/Feedback';
import { ProHeader, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { MessagePro } from '../../components/MessagePro';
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

/**
 * A link she cancelled (or one that never existed) and one past its 30 days. A cancelled link names nobody. An expired
 * one names her public address (P6, W8a), so the page shows who sent it and the way to ask her for a new link on
 * WhatsApp; without it (an older server, her page taken down) it names nobody either.
 */
export function LinkGone({ code, slug = null }: { code: 'notFound' | 'expired'; slug?: string | null }): JSX.Element {
  const { t } = useI18n();
  if (code === 'expired' && slug !== null) return <ExpiredWithProfessional slug={slug} />;
  return code === 'expired' ? (
    <FullState title={t('state.expired.title')} text={t('cl10.expired.text')} testId="form-link-expired" />
  ) : (
    <FullState title={t('cl10.gone.title')} text={t('cl10.gone.text')} testId="form-link-gone" />
  );
}

/** W8a: the expired link under her name and photo, with "Message {name} on WhatsApp" (or the calm line without a number). */
function ExpiredWithProfessional({ slug }: { readonly slug: string }): JSX.Element {
  const { t } = useI18n();
  const { state } = useAsync(() => api.getPublicPage(slug), [slug]);
  if (state.status === 'loading') return <SkeletonScreen />;
  if (state.status !== 'ready') return <FullState title={t('state.expired.title')} text={t('cl10.expired.text')} testId="form-link-expired" />;
  return <ExpiredNamed professional={state.data} />;
}

function ExpiredNamed({ professional }: { readonly professional: ProfessionalLite }): JSX.Element {
  const { t } = useI18n();
  useDocumentTitle(t('state.expired.title'));
  return (
    <Screen top={<Top professional={professional} />} footer>
      <div class="state" data-testid="form-link-expired">
        <Title>{t('state.expired.title')}</Title>
        <p class="lead">{t('cl10.expired.text')}</p>
        <MessagePro url={whatsAppUrl(professional.whatsappE164, '')} name={professional.firstName} testId="form-link-expired-ask" />
      </div>
    </Screen>
  );
}
