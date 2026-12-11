// D280 (BB12): where her page preview ends. After the time, a client would type her name and phone and confirm; the
// preview stops here instead, holds nothing, books nothing and tells no one.

import type { JSX } from 'preact';

import type { PublicProfile } from '../../api/types';
import { slugRoute } from '../../app/router';
import { LinkButton } from '../../components/Button';
import { SkeletonScreen } from '../../components/Feedback';
import { Footer, Screen, Title, TopBar, useDocumentTitle } from '../../components/Layout';
import { usePart } from '../../i18n';

export function PreviewEnd({ profile }: { profile: PublicProfile }): JSX.Element {
  const t = usePart('preview');
  useDocumentTitle(t === null ? null : t('pv.end.title'));
  if (t === null) return <SkeletonScreen />;
  return (
    <Screen top={<TopBar back={slugRoute(profile.slug, 'time')} />}>
      <div class="state" data-testid="preview-end">
        <Title>{t('pv.end.title')}</Title>
        <p class="lead">{t('pv.end.text')}</p>
        <LinkButton to={slugRoute(profile.slug)} variant="secondary" testId="preview-restart">
          {t('pv.end.back')}
        </LinkButton>
      </div>
      <Footer />
    </Screen>
  );
}
