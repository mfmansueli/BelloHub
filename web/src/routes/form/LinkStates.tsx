// The ends of a form link (FORMS-B), shared by her own form and the health form: sent, already answered, and a link
// that is gone or expired. No appointment is behind a form link, so nothing here points to one: the honest last step
// is "you can close this page".

import type { ComponentChildren, JSX } from 'preact';

import { api } from '../../api/client';
import type { ProfessionalLite } from '../../api/types';
import { useFormatter } from '../../app/context';
import { useAsync } from '../../app/useAsync';
import { FullState, Seal, SkeletonScreen } from '../../components/Feedback';
import { ProHeader, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { MessagePro } from '../../components/MessagePro';
import { useI18n, usePart } from '../../i18n';
import type { LinkErrorCode } from '../../app/TokenLayout';
import { deviceTimeZone } from '../../lib/datetime';
import { whatsAppUrl } from '../../lib/whatsapp';
import { BackToChat } from './BackToChat';
import { receivedWhen } from './visitTime';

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
export function LinkDone({ professional, kind = 'form', children }: { professional: ProfessionalLite; kind?: 'form' | 'consent'; children?: ComponentChildren }): JSX.Element {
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
        {/* P9 (W7f): the signed consent offers the client her own copy, made on this device. */}
        {children}
        <p class="meta">{t('cl10.close')}</p>
      </div>
    </Screen>
  );
}

/**
 * One answer per link (W8b): a second visit, or a second device, finds the first answer already with her. A consent
 * says it was signed, a form that it was answered; there is nothing to do again either way. P9 (D254): with the time
 * the answer arrived, "{name} received it on 8 Dec at 9:30" (in the lazy `forms` words; nothing until they arrive).
 */
export function LinkAnswered({ professional, kind = 'form', answeredAt }: { professional: ProfessionalLite; kind?: 'form' | 'consent'; answeredAt?: string | undefined }): JSX.Element {
  const { t } = useI18n();
  const title = kind === 'consent' ? t('cl11.answered.title') : t('cl10.answered.title');
  useDocumentTitle(title);
  return (
    <Screen top={<Top professional={professional} />} footer>
      <div class="state" data-testid="form-link-answered">
        <Title>{title}</Title>
        <p class="lead">{kind === 'consent' ? t('cl11.answered.text', { name: professional.firstName }) : t('cl10.answered.text', { name: professional.firstName })}</p>
        <AnsweredWhen name={professional.firstName} answeredAt={answeredAt} />
        <p class="meta">{t('cl10.close')}</p>
      </div>
    </Screen>
  );
}

/** P9 (W8b, D254): "{name} received it on 8 Dec at 9:30", in the reader's time zone; nothing without the time. */
function AnsweredWhen({ name, answeredAt }: { readonly name: string; readonly answeredAt: string | undefined }): JSX.Element | null {
  const t = usePart('forms');
  const when = receivedWhen(useFormatter(), answeredAt, deviceTimeZone());
  if (t === null || when === null) return null;
  return (
    <p class="meta" data-testid="form-link-answered-when">
      {t('flink.answeredWhen', { name, date: when.date, time: when.time })}
    </p>
  );
}

/**
 * A link that never existed, one she cancelled and one past its 30 days. An unknown link names nobody. An expired or
 * cancelled one names her public address (P6, W8a; W8c), so the page shows who sent it and the way to ask her on
 * WhatsApp; without it (an older server, her page taken down) it names nobody either.
 */
export function LinkGone({ code, slug = null }: { code: LinkErrorCode; slug?: string | null }): JSX.Element {
  if (code !== 'notFound' && slug !== null) return <EndedWithProfessional end={code} slug={slug} />;
  return <EndedUnnamed end={code} />;
}

type NamedEnd = Exclude<LinkErrorCode, 'notFound'>;

/** The end with nobody named: the general words (a cancelled link reads as one that no longer works). */
function EndedUnnamed({ end }: { readonly end: LinkErrorCode }): JSX.Element {
  const { t } = useI18n();
  return end === 'expired' ? (
    <FullState title={t('state.expired.title')} text={t('cl10.expired.text')} testId="form-link-expired" />
  ) : (
    <FullState title={t('cl10.gone.title')} text={t('cl10.gone.text')} testId={end === 'cancelled' ? 'form-link-cancelled' : 'form-link-gone'} />
  );
}

/** W8a, W8c: the ended link under her name and photo, with "Message {name} on WhatsApp" (or the calm line without a number). */
function EndedWithProfessional({ end, slug }: { readonly end: NamedEnd; readonly slug: string }): JSX.Element {
  const { state } = useAsync(() => api.getPublicPage(slug), [slug]);
  if (state.status === 'loading') return <SkeletonScreen />;
  if (state.status !== 'ready') return <EndedUnnamed end={end} />;
  return <EndedNamed end={end} professional={state.data} />;
}

function EndedNamed({ end, professional }: { readonly end: NamedEnd; readonly professional: ProfessionalLite }): JSX.Element {
  const { t } = useI18n();
  // W8c: "{name} canceled this request" lives in the lazy `forms` words (the language files are at their budget);
  // until they arrive, the general "no longer works" line.
  const forms = usePart('forms');
  const title = end === 'expired' ? t('state.expired.title') : t('cl10.gone.title');
  const text = end === 'expired' ? t('cl10.expired.text') : forms !== null ? forms('flink.cancelled', { name: professional.firstName }) : t('cl10.gone.text');
  useDocumentTitle(title);
  return (
    <Screen top={<Top professional={professional} />} footer>
      <div class="state" data-testid={`form-link-${end}`}>
        <Title>{title}</Title>
        <p class="lead">{text}</p>
        <MessagePro url={whatsAppUrl(professional.whatsappE164, '')} name={professional.firstName} testId={`form-link-${end}-ask`} />
      </div>
    </Screen>
  );
}
