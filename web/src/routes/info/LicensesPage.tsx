// /legal/licenses: the license texts of the libraries on the page (decision R). They are legal texts of other people, so
// they are shown as they are, in English and left to right, and loaded only here.

import type { JSX } from 'preact';

import { ApiError } from '../../api/errors';
import { useAsync } from '../../app/useAsync';
import { Button, LinkButton } from '../../components/Button';
import { ErrorNotice } from '../../components/Feedback';
import { LanguageChooser } from '../../components/LanguageSheet';
import { Footer, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { useT } from '../../i18n';
import { loadLicenses } from '../../lib/phone/licenses';
import { InfoLinks } from './InfoLinks';

export function LicensesPage(): JSX.Element {
  const t = useT();
  const { state, reload } = useAsync(() => loadLicenses(), []);
  useDocumentTitle(t('info.link.licenses'));
  return (
    <Screen>
      <LanguageChooser offered={[]} />
      <div class="stack" data-testid="info-page-licenses">
        <div>
          <Title>{t('info.link.licenses')}</Title>
          <p class="lead">{t('info.licenses.lead')}</p>
        </div>
        <div aria-busy={state.status === 'loading' ? 'true' : undefined}>
          {state.status === 'ready' ? (
            <p class="meta license-text" lang="en" dir="ltr" data-testid="license-text">
              {state.data}
            </p>
          ) : null}
        </div>
        {state.status === 'error' ? (
          <div class="stack-sm">
            <ErrorNotice error={new ApiError('network')} />
            <Button variant="secondary" inline onClick={reload} testId="licenses-retry">{t('common.retry')}</Button>
          </div>
        ) : null}
      </div>
      <p class="center">
        <LinkButton to="/" variant="link">{t('landing.home')}</LinkButton>
      </p>
      <InfoLinks current="licenses" />
      <Footer />
    </Screen>
  );
}
