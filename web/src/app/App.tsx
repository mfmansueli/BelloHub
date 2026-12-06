// The router outlet. One component per route of docs/10 section 2; every slug route sits inside the professional's
// layout (her page, her languages, her time zone), every token route inside the token layout.

import { Component, type ComponentChildren, type JSX } from 'preact';
import { useEffect } from 'preact/hooks';

import { api } from '../api/client';
import type { PublicProfile } from '../api/types';
import { FullState } from '../components/Feedback';
import { Footer, Screen, Title, useDocumentTitle } from '../components/Layout';
import { ManagePage } from '../routes/manage/ManagePage';
import { ReschedulePage } from '../routes/manage/ReschedulePage';
import { CancelPage } from '../routes/manage/CancelPage';
import { PortalPage } from '../routes/portal/PortalPage';
import { RebookPage } from '../routes/portal/RebookPage';
import { BookingHome } from '../routes/booking/BookingHome';
import { ConfirmedStep } from '../routes/booking/ConfirmedStep';
import { FindPage } from '../routes/booking/FindPage';
import { FirstVisitStep } from '../routes/booking/FirstVisitStep';
import { ReviewStep } from '../routes/booking/ReviewStep';
import { ServiceStep } from '../routes/booking/ServiceStep';
import { OfferStep } from '../routes/booking/OfferStep';
import { TimeStep } from '../routes/booking/TimeStep';
import { VerifyStep } from '../routes/booking/VerifyStep';
import { YouStep } from '../routes/booking/YouStep';
import { HelpPage } from '../routes/info/HelpPage';
import { InfoLinks } from '../routes/info/InfoLinks';
import { LegalPage } from '../routes/info/LegalPage';
import { LicensesPage } from '../routes/info/LicensesPage';
import type * as IntakeModule from '../routes/form/IntakePage';
import type * as CheckInModule from '../routes/checkin/CheckInPage';
import type * as MyDataModule from '../routes/data/MyDataPage';
import type * as FormLinkModule from '../routes/form/FormLinkPage';
import type * as F3HarnessModule from '../routes/form/harness/F3Harness';
import { languageStore, useI18n, useT } from '../i18n';
import { LanguageChooser } from '../components/LanguageSheet';
import { LazyPage } from './LazyPage';
import { navigate, offerKeyOf, slugRoute, useRoute, type Route, type SlugStep } from './router';
import { SlugLayout } from './pageData';
import { TokenLayout } from './TokenLayout';

const loadIntake = (): Promise<typeof IntakeModule> => import('../routes/form/IntakePage');
const loadCheckIn = (): Promise<typeof CheckInModule> => import('../routes/checkin/CheckInPage');
const loadMyData = (): Promise<typeof MyDataModule> => import('../routes/data/MyDataPage');
const loadFormLink = (): Promise<typeof FormLinkModule> => import('../routes/form/FormLinkPage');
// F3 phase A: the photo, file and consent steps on their own, for the Playwright tests only. The condition is a constant
// once built, so a production build drops the branch and its chunk.
const loadF3Harness = (): Promise<typeof F3HarnessModule> => import('../routes/form/harness/F3Harness');

function SlugStepView({ profile, step }: { profile: PublicProfile; step: SlugStep }): JSX.Element {
  switch (step) {
    case 'home':
      return <BookingHome profile={profile} />;
    case 'service':
      return <ServiceStep profile={profile} />;
    case 'professional':
      // One professional in v1 (D5): the screen exists in the design and sends her on.
      return <Redirect to={slugRoute(profile.slug, 'service')} />;
    case 'time': {
      const offer = offerKeyOf(window.location.search);
      return offer === null ? <TimeStep profile={profile} /> : <OfferStep profile={profile} holdKey={offer} />;
    }
    case 'you':
      return <YouStep profile={profile} />;
    case 'verify':
      return <VerifyStep profile={profile} />;
    case 'firstVisit':
      return <FirstVisitStep profile={profile} />;
    case 'review':
      return <ReviewStep profile={profile} />;
    case 'booked':
      return <ConfirmedStep profile={profile} />;
    case 'find':
      return <FindPage profile={profile} />;
  }
}

function Redirect({ to }: { to: Route }): null {
  useEffect(() => {
    navigate(to, true);
  }, [to]);
  return null;
}

function Landing(): JSX.Element {
  const t = useT();
  useDocumentTitle(t('landing.title'));
  return (
    <Screen>
      <LanguageChooser offered={[]} />
      <div class="state">
        <Title>{t('landing.title')}</Title>
        <p class="lead">{t('landing.text')}</p>
      </div>
      <InfoLinks />
      <Footer />
    </Screen>
  );
}

function NotFound(): JSX.Element {
  const t = useT();
  return <FullState title={t('state.notFound.title')} text={t('state.notFound.text')} testId="not-found" />;
}

function ManageView({ token, step }: { token: string; step: 'manage' | 'reschedule' | 'cancel' }): JSX.Element {
  return (
    <TokenLayout load={() => api.getBooking(token)} deps={[token, step]} professionalOf={(booking) => booking.professional}>
      {(booking, _update, reload) => {
        switch (step) {
          case 'manage':
            return <ManagePage token={token} booking={booking} reload={reload} />;
          case 'reschedule':
            return <ReschedulePage token={token} booking={booking} />;
          case 'cancel':
            return <CancelPage token={token} booking={booking} />;
        }
      }}
    </TokenLayout>
  );
}

function PortalView({ token }: { token: string }): JSX.Element {
  return (
    <TokenLayout load={() => api.getPortal(token)} deps={[token]} professionalOf={(portal) => portal.professional}>
      {(portal) => <PortalPage token={token} portal={portal} />}
    </TokenLayout>
  );
}

function RouteView({ route }: { route: Route }): JSX.Element {
  switch (route.kind) {
    case 'landing':
      return <Landing />;
    case 'privacy':
    case 'terms':
    case 'accessibility':
    case 'impressum':
      return <LegalPage page={route.kind} />;
    case 'help':
      return <HelpPage />;
    case 'licenses':
      return <LicensesPage />;
    case 'notFound':
      return <NotFound />;
    case 'slug':
      return <SlugLayout slug={route.slug}>{(profile) => <SlugStepView profile={profile} step={route.step} />}</SlugLayout>;
    case 'manage':
      switch (route.step) {
        case 'manage':
        case 'reschedule':
        case 'cancel':
          return <ManageView token={route.token} step={route.step} />;
        case 'rebook':
          return <RebookPage token={route.token} kind="manage" />;
        case 'form':
          return <LazyPage key="form" load={loadIntake}>{({ IntakePage }) => <IntakePage token={route.token} />}</LazyPage>;
        case 'checkin':
          return <LazyPage key="checkin" load={loadCheckIn}>{({ CheckInPage }) => <CheckInPage token={route.token} />}</LazyPage>;
        case 'data':
          return <LazyPage key="data" load={loadMyData}>{({ MyDataPage }) => <MyDataPage token={route.token} />}</LazyPage>;
      }
      break;
    case 'portal':
      return route.step === 'home' ? <PortalView token={route.token} /> : <RebookPage token={route.token} kind="portal" />;
    case 'formLink':
      return <LazyPage key="formLink" load={loadFormLink}>{({ FormLinkPage }) => <FormLinkPage token={route.token} />}</LazyPage>;
  }
  return <NotFound />;
}

/** The last line of defence: a friendly page, and only an error code ever leaves the component (docs/10 section 5). */
class ErrorBoundary extends Component<{ children: ComponentChildren }, { failed: boolean }> {
  override state = { failed: false };

  static override getDerivedStateFromError(): { failed: boolean } {
    return { failed: true };
  }

  override render(): ComponentChildren {
    if (!this.state.failed) return this.props.children;
    const t = languageStore.get().t;
    return (
      <FullState
        title={t('state.crash.title')}
        text={t('state.crash.text')}
        action={{ label: t('common.retry'), onClick: () => { window.location.reload(); } }}
        testId="crash"
      />
    );
  }
}

export function App(): JSX.Element {
  const route = useRoute();
  const { t } = useI18n();
  if (import.meta.env.MODE === 'e2e' && window.location.pathname.startsWith('/__f3/')) {
    return <LazyPage key="f3" load={loadF3Harness}>{({ F3Harness }) => <F3Harness />}</LazyPage>;
  }
  return (
    <ErrorBoundary>
      <a class="skip" href="#main">{t('common.skip')}</a>
      <RouteView route={route} />
    </ErrorBoundary>
  );
}
