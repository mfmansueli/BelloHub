// The frame of every page opened with a personal link (/m/{token}, /p/{token}, /f/{token}): it loads what the link opens,
// picks the page language from the professional's offered languages, and turns an unknown or expired link into a
// friendly page (docs/10 section 2). The token is only ever held in memory and the URL.

import type { ComponentChildren, JSX } from 'preact';
import { useEffect, useState } from 'preact/hooks';

import { ApiError } from '../api/errors';
import type { ProfessionalLite } from '../api/types';
import { api } from '../api/client';
import { Link } from '../components/Button';
import { FullState, SkeletonScreen } from '../components/Feedback';
import { languageForPage, setLanguage, useI18n } from '../i18n';
import { ProfessionalProvider } from './context';
import { isValidSlug, slugRoute } from './router';
import { useAsync } from './useAsync';

/** The ends of a personal link the page turns into a friendly page instead of "try again". */
export type LinkErrorCode = 'notFound' | 'expired' | 'cancelled';

interface Props<T> {
  /** Loads what the link opens. Called again on retry. */
  readonly load: () => Promise<T>;
  readonly deps: readonly unknown[];
  readonly professionalOf: (data: T) => ProfessionalLite;
  readonly children: (data: T, update: (next: T) => void, reload: () => void) => ComponentChildren;
  /**
   * A link with its own words for "gone", "cancelled" and "expired": a form link has no visit that is over and no booking
   * page to send her to, so the booking links' expired page would say the wrong thing. `slug` is her public address when
   * the server named it on an expired or cancelled link (WEB-05, W8a, W8c), never anything about the client.
   */
  readonly linkError?: (code: LinkErrorCode, slug: string | null) => JSX.Element;
}

export function TokenLayout<T>({ load, deps, professionalOf, children, linkError }: Props<T>): JSX.Element {
  const { state, reload } = useAsync(load, deps);
  const { t, locale, ready } = useI18n();
  const [override, setOverride] = useState<{ base: unknown; data: T } | null>(null);

  const loaded = state.status === 'ready' ? state.data : null;
  // A newer load replaces what an action had updated.
  const data = override !== null && override.base === loaded ? override.data : loaded;
  const professional = data === null ? null : professionalOf(data);
  const wanted = professional === null ? null : languageForPage(professional.locales, professional.defaultLocale);
  useEffect(() => {
    if (wanted !== null && wanted !== locale) void setLanguage(wanted);
  }, [wanted, locale]);

  if (state.status === 'error') {
    const error = state.error;
    if (error instanceof ApiError && (error.code === 'notFound' || error.code === 'expired' || error.code === 'cancelled')) {
      const slug = error.code !== 'notFound' && error.slug !== undefined && isValidSlug(error.slug) ? error.slug : null;
      if (linkError !== undefined) return linkError(error.code, slug);
      // Only a form link can be cancelled (it has its own words); a booking link never hears it.
      return <ExpiredLink slug={error.code === 'expired' ? slug : null} />;
    }
    return <FullState title={t('state.loadFailed.title')} text={t('state.loadFailed.text')} action={{ label: t('common.retry'), onClick: reload }} testId="load-failed" />;
  }
  if (data === null || professional === null || !ready || wanted !== locale) return <SkeletonScreen />;
  return (
    <ProfessionalProvider professional={professional}>
      {children(
        data,
        (next) => {
          setOverride({ base: loaded, data: next });
        },
        reload,
      )}
    </ProfessionalProvider>
  );
}

/**
 * An unknown or expired link. WEB-05: a link that expired (also once its booking was purged) names the professional's
 * public address and nothing about the client, so the page leads to her booking page ("Book with {name}") and to
 * "Find my appointment" instead of a dead end. A link that never existed names nothing.
 */
export function ExpiredLink({ slug = null }: { readonly slug?: string | null }): JSX.Element {
  const { t } = useI18n();
  if (slug === null) return <FullState title={t('state.expired.title')} text={t('state.expired.textNoName')} testId="expired" />;
  return <ExpiredWithPage slug={slug} />;
}

function ExpiredWithPage({ slug }: { readonly slug: string }): JSX.Element {
  const { t } = useI18n();
  // Her first name makes the way out concrete; without it (her page is offline) the links still work.
  const { state } = useAsync(() => api.getPublicPage(slug), [slug]);
  if (state.status === 'loading') return <SkeletonScreen />;
  const name = state.status === 'ready' ? state.data.firstName : null;
  return (
    <FullState title={t('state.expired.title')} text={t('state.expired.textOver')} testId="expired">
      <div class="stack-sm">
        <Link to={slugRoute(slug)} class="btn btn-primary" testId="expired-book">
          {name === null ? t('state.expired.bookPage') : t('bk9.bookWith', { name })}
        </Link>
        <Link to={slugRoute(slug, 'find')} class="btn btn-secondary" testId="expired-find">
          {t('bk11.title')}
        </Link>
      </div>
    </FullState>
  );
}
