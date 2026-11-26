// The way between Bello Hub's own pages (wave 5 AX-S): privacy, terms, help and the accessibility statement. Every
// one of them, and the landing page, ends with it, so the App Store's support, privacy and terms URLs lead to each other.

import type { JSX } from 'preact';

import { Link } from '../../components/Button';
import { useT } from '../../i18n';

export type InfoPage = 'privacy' | 'terms' | 'help' | 'accessibility';

const PAGES: readonly { readonly page: InfoPage; readonly key: string }[] = [
  { page: 'help', key: 'info.link.help' },
  { page: 'privacy', key: 'legal.privacyLink' },
  { page: 'terms', key: 'info.link.terms' },
  { page: 'accessibility', key: 'info.link.accessibility' },
];

/** The other pages as links; the page she is on is left out rather than linked to itself. */
export function InfoLinks({ current }: { current?: InfoPage }): JSX.Element {
  const t = useT();
  return (
    <nav class="center" aria-label={t('info.nav.label')} data-testid="info-links">
      {PAGES.filter(({ page }) => page !== current).map(({ page, key }) => (
        <Link key={page} to={{ kind: page }} class="link-button" testId={`info-link-${page}`}>
          {t(key)}
        </Link>
      ))}
    </nav>
  );
}
