// The way between Bello Hub's own pages (wave 5 AX-S): privacy, terms, help and the accessibility statement, and the
// Impressum where it is written in the page's language (German, D105). Every one of them, and the landing page, ends
// with it, so the App Store's support, privacy and terms URLs lead to each other.

import type { JSX } from 'preact';

import { LinkButton } from '../../components/Button';
import { useI18n, useT } from '../../i18n';
import { hasLegal } from '../../legal';
import type { LocaleId } from '../../lib/locales';

export type InfoPage = 'privacy' | 'terms' | 'help' | 'accessibility' | 'impressum' | 'licenses';

const PAGES: readonly { readonly page: InfoPage; readonly key: string }[] = [
  { page: 'help', key: 'info.link.help' },
  { page: 'privacy', key: 'legal.privacyLink' },
  { page: 'terms', key: 'info.link.terms' },
  { page: 'accessibility', key: 'info.link.accessibility' },
  { page: 'impressum', key: 'info.link.impressum' },
  { page: 'licenses', key: 'info.link.licenses' },
];

/** Whether a page is offered in this language: the Impressum only where its text exists (German), the rest always. */
export function offersInfoPage(page: InfoPage, locale: LocaleId): boolean {
  return page !== 'impressum' || hasLegal('impressum', locale);
}

/** The other pages as links; the page she is on is left out rather than linked to itself. */
export function InfoLinks({ current }: { current?: InfoPage }): JSX.Element {
  const t = useT();
  const { locale } = useI18n();
  return (
    <nav class="center" aria-label={t('info.nav.label')} data-testid="info-links">
      {PAGES.filter(({ page }) => page !== current && offersInfoPage(page, locale)).map(({ page, key }) => (
        <LinkButton key={page} to={{ kind: page }} variant="link" testId={`info-link-${page}`}>
          {t(key)}
        </LinkButton>
      ))}
    </nav>
  );
}
