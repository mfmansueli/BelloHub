// The professional's public page, loaded once per slug and shared by every screen of her booking flow. The layout
// also picks the page language from what she offers (docs/07 section 7) and puts her in scope for the formatters.

import type { ComponentChildren, JSX } from 'preact';
import { useEffect } from 'preact/hooks';

import { api } from '../api/client';
import { ApiError } from '../api/errors';
import type { PublicProfile } from '../api/types';
import { FullState, SkeletonScreen } from '../components/Feedback';
import { languageForPage, setLanguage, useI18n, usePart } from '../i18n';
import { ProfessionalProvider } from './context';
import { parseRoute, routeStore } from './router';
import { useAsync } from './useAsync';

/** One request per slug (the client caches it); a failure is forgotten so a retry asks again. */
export function loadPublicPage(slug: string): Promise<PublicProfile> {
  return api.getPublicPage(slug);
}

export function forgetPublicPage(slug: string): void {
  api.forgetPublicPage(slug);
}

interface SlugLayoutProps {
  readonly slug: string;
  readonly children: (profile: PublicProfile) => ComponentChildren;
}

/**
 * D280 (BB11, BB12): her draft page, from a preview token, with the same screens and languages as her page. Never
 * indexed (a robots meta here, and `X-Robots-Tag` on /v/** in hosting.json); a token that ended says so, with the
 * way back: her app opens a new one.
 */
export function PreviewLayout({ token, children }: { token: string; children: (profile: PublicProfile) => ComponentChildren }): JSX.Element {
  const { state, reload } = useAsync(() => api.getPreviewPage(token), [token]);
  const { t, locale, ready } = useI18n();
  const profile = state.status === 'ready' ? state.data : null;
  const wanted = profile === null ? null : languageForPage(profile.locales, profile.defaultLocale);
  useEffect(() => {
    if (wanted !== null && wanted !== locale) void setLanguage(wanted);
  }, [wanted, locale]);
  useEffect(() => {
    const robots = document.createElement('meta');
    robots.name = 'robots';
    robots.content = 'noindex, nofollow';
    document.head.append(robots);
    return () => {
      robots.remove();
    };
  }, []);

  if (state.status === 'error') {
    const ended = state.error instanceof ApiError && state.error.code === 'notFound';
    return ended ? (
      <PreviewEnded />
    ) : (
      <FullState
        title={t('state.loadFailed.title')}
        text={t('state.loadFailed.text')}
        action={{ label: t('common.retry'), onClick: reload }}
        testId="load-failed"
      />
    );
  }
  if (profile === null || !ready || wanted !== locale) return <SkeletonScreen />;
  return <ProfessionalProvider professional={profile}>{children(profile)}</ProfessionalProvider>;
}

/** A preview token that ended (D280): what happened, and that her app opens a new one. */
function PreviewEnded(): JSX.Element {
  const t = usePart('preview');
  if (t === null) return <SkeletonScreen />;
  return <FullState title={t('pv.ended.title')} text={t('pv.ended.text')} testId="preview-ended" />;
}

export function SlugLayout({ slug, children }: SlugLayoutProps): JSX.Element {
  const { state, reload } = useAsync(() => loadPublicPage(slug), [slug]);
  const { t, locale, ready } = useI18n();

  const profile = state.status === 'ready' ? state.data : null;
  const wanted = profile === null ? null : languageForPage(profile.locales, profile.defaultLocale);
  useEffect(() => {
    if (wanted !== null && wanted !== locale) void setLanguage(wanted);
  }, [wanted, locale]);
  // D62-10: an address she left answers with her new page; the address bar shows where it lives now (same step and
  // query, so an offer link keeps working), and the old address is not kept in the history.
  const moved = profile !== null && profile.slug !== slug ? profile.slug : null;
  useEffect(() => {
    if (moved === null) return;
    const rest = window.location.pathname.split('/').slice(2).join('/');
    const path = `/${moved}${rest === '' ? '' : `/${rest}`}`;
    window.history.replaceState(null, '', path + window.location.search + window.location.hash);
    routeStore.set(parseRoute(path));
  }, [moved]);

  if (state.status === 'error') {
    const notFound = state.error instanceof ApiError && state.error.code === 'notFound';
    return notFound ? (
      <FullState title={t('state.notFound.title')} text={t('state.notFound.text')} testId="not-found" />
    ) : (
      <FullState
        title={t('state.loadFailed.title')}
        text={t('state.loadFailed.text')}
        action={{ label: t('common.retry'), onClick: () => { forgetPublicPage(slug); reload(); } }}
        testId="load-failed"
      />
    );
  }
  if (profile === null || !ready || wanted !== locale || moved !== null) return <SkeletonScreen />;
  return <ProfessionalProvider professional={profile}>{children(profile)}</ProfessionalProvider>;
}
