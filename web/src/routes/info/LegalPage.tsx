// A Bello Hub text on a page of its own: /privacy, /terms, /accessibility (wave 5 AX-S) and /impressum (German only, D105). The text comes from legal/
// in the page's language (web/scripts/build-legal.ts); the page adds the language chooser and the way to the others.

import type { JSX } from 'preact';

import { LinkButton } from '../../components/Button';
import { Footer, Screen, useDocumentTitle } from '../../components/Layout';
import { LanguageChooser } from '../../components/LanguageSheet';
import { LegalDocumentView } from '../../components/Legal';
import { useT } from '../../i18n';
import type { LegalDocument } from '../../legal';
import { InfoLinks, type InfoPage } from './InfoLinks';

const DOCUMENTS: Readonly<Record<Exclude<InfoPage, 'help' | 'licenses'>, { readonly document: LegalDocument; readonly titleKey: string }>> = {
  privacy: { document: 'privacy-policy', titleKey: 'legal.privacyLink' },
  terms: { document: 'terms-dpa', titleKey: 'info.link.terms' },
  accessibility: { document: 'accessibility-statement', titleKey: 'info.accessibility.title' },
  impressum: { document: 'impressum', titleKey: 'info.link.impressum' },
};

export function LegalPage({ page }: { page: Exclude<InfoPage, 'help' | 'licenses'> }): JSX.Element {
  const t = useT();
  const { document, titleKey } = DOCUMENTS[page];
  useDocumentTitle(t(titleKey));
  return (
    <Screen>
      <LanguageChooser offered={[]} />
      <div data-testid={`info-page-${page}`}>
        <LegalDocumentView document={document} professionalName="Bello Hub" withTitle />
      </div>
      <p class="center">
        <LinkButton to="/" variant="link">{t('landing.home')}</LinkButton>
      </p>
      <InfoLinks current={page} />
      <Footer />
    </Screen>
  );
}
