// Bk-10: "Maria will confirm this one." The booking was created and waits for the professional. The server says why
// only coarsely (API.md 5.8 `approval`, JOURNEY-06): her first booking ("newClient", which also covers the free
// registrations: nothing about money or limits, D42) or "personal" (she confirms this client's bookings herself, the
// no-show limit, never with a count), so a returning client is never told she is new. And the other case: online booking is
// paused for this client only, with a way to message her. A verified request shows its own personal link (WEB-08): it
// opens the request's page, which says whether she confirmed and lets the client change or cancel. A verified request
// may also send her photo (D177, PhotoOffer): a new client is the one the professional does not know yet.
//
// A request made with "Confirm on WhatsApp" (the code never arrived, API.md 5.8 `whatsapp`) has its own version: the
// reference code, the message to send her (prefilled in the page language with the first name, service, time and
// reference so she can match it), and when the time is released if she does not confirm. Opening WhatsApp is the
// client's own tap: an automatic jump after the network call is blocked by in-app browsers and would lose this page.

import type { JSX } from 'preact';
import { useEffect, useState } from 'preact/hooks';

import type { PublicProfile } from '../../api/types';
import { useFormatter } from '../../app/context';
import { manageRoute, navigate, slugRoute } from '../../app/router';
import { allowedStep } from '../../app/booking/machine';
import { dispatchBooking, useBooking } from '../../app/booking/store';
import { useRecall } from '../../app/booking/recall';
import { isHomeVisit } from '../../app/booking/where';
import { Button, ExternalLink, LinkButton } from '../../components/Button';
import { Icon } from '../../components/Icon';
import { Seal, StatusLine } from '../../components/Feedback';
import { Footer, ProHeader, Screen, Title, useDocumentTitle } from '../../components/Layout';
import { MessageButton, NoMessageNumber } from '../../components/MessagePro';
import { PersonalLink } from '../../components/PersonalLink';
import { HomeVisitCard } from '../../components/PlaceCard';
import { useI18n } from '../../i18n';
import { linkBase } from '../../lib/config';
import { whatsAppUrl } from '../../lib/whatsapp';
import { HomeAddressSend } from './HomeAddressSend';
import { PhotoOffer } from './PhotoOffer';
import { draftChoice } from '../../app/booking/choice';

export function ReviewStep({ profile }: { profile: PublicProfile }): JSX.Element | null {
  const { t } = useI18n();
  const format = useFormatter();
  const [state, dispatch] = useBooking(profile.slug, profile.regionCode);
  const recalling = useRecall(profile.slug, state, dispatch);
  const [why, setWhy] = useState(false);
  const result = state.result;
  useDocumentTitle(result?.status === 'paused' ? t('bk10.blocked.title') : t('bk10.title', { name: profile.firstName }));

  const redirect = !recalling && allowedStep('review', state) !== 'review';
  useEffect(() => {
    if (redirect) navigate(slugRoute(profile.slug), true);
  }, [redirect, profile.slug]);
  if (redirect || result === null) return null;

  const backToPage = (): void => {
    dispatchBooking(profile.slug, profile.regionCode, { type: 'reset' });
    navigate(slugRoute(profile.slug));
  };

  if (result.status === 'paused') {
    const message = whatsAppUrl(profile.whatsappE164, t('wa.blocked', { name: profile.firstName }));
    return (
      <Screen
        top={<header class="topbar"><ProHeader professional={profile} /></header>}
        bar={message === null ? undefined : <MessageButton url={message} name={profile.firstName} />}
        help={message === null ? <NoMessageNumber name={profile.firstName} /> : undefined}
        footer
      >
        <div class="stack">
          <Title>{t('bk10.blocked.title')}</Title>
          <p class="lead" data-testid="blocked-text">{t('bk10.blocked.text', { name: profile.firstName })}</p>
        </div>
        <div class="stack-sm">
          <Button variant="secondary" expanded={why} controls="why" onClick={() => { setWhy((value) => !value); }} testId="why">
            {t('bk10.why')}
            <Icon name="chevron" />
          </Button>
          {why ? (
            <div id="why" class="well stack-sm" data-testid="why-text">
              {/* JOURNEY-20: missed appointments are named only when they are the cause (not when she stopped it by hand). */}
              {result.cause === 'noShows' ? (
                <p>{t('bk10.whyText', { name: profile.firstName, window: format.hours(profile.policy.freeWindowHours) })}</p>
              ) : null}
              <p>{t('bk10.whyMore', { name: profile.firstName })}</p>
            </div>
          ) : null}
        </div>
        <Button variant="tertiary" onClick={backToPage}>
          {t('bk10.back', { name: profile.displayName })}
        </Button>
      </Screen>
    );
  }

  const draft = state.draft;
  const chosen = draftChoice(profile, draft);
  const service = chosen?.service;
  if (result.status === 'pendingApproval' && result.reference !== undefined) {
    const firstName = draft.name.trim().split(/\s+/)[0] ?? '';
    const message = whatsAppUrl(
      profile.whatsappE164,
      t('wa.unverified', {
        name: profile.firstName,
        client: firstName,
        service: result.serviceName,
        date: format.longDate(result.startsAt),
        time: format.time(result.startsAt),
        reference: result.reference,
      }),
    );
    return (
      <Screen
        top={<header class="topbar"><ProHeader professional={profile} /></header>}
        bar={
          message === null ? undefined : (
            <ExternalLink href={message} variant="primary" testId="send-whatsapp">
              {t('bk10.wa.send', { name: profile.firstName })}
            </ExternalLink>
          )
        }
        help={message === null ? <NoMessageNumber name={profile.firstName} /> : undefined}
        footer
      >
        <div class="stack">
          <Seal tone="amber" />
          <Title>{t('bk10.wa.title', { name: profile.firstName })}</Title>
          <p class="lead" data-testid="unverified-text">
            {t('bk10.wa.text', { name: profile.firstName })}
          </p>
        </div>

        <section class="card stack-sm" aria-labelledby="reference-title" data-testid="reference-card">
          <h2 id="reference-title" class="meta">
            {t('bk10.wa.reference')}
          </h2>
          <p class="moment tn" dir="ltr" data-testid="reference">
            {result.reference}
          </p>
          <hr class="rule" />
          <b class="strong">
            <bdi>{result.serviceName}</bdi>
          </b>
          <p class="meta tn">{`${format.longDate(result.startsAt)} · ${format.time(result.startsAt)}`}</p>
        </section>

        {isHomeVisit(result) ? (
          <HomeVisitCard>
          <HomeAddressSend slug={profile.slug} firstName={profile.firstName} country={profile.regionCode} inboxKey={profile.inboxKey} manageToken={result.manageToken} bookingId={result.bookingId} address={draft.address} />
        </HomeVisitCard>
        ) : null}

        {result.requestExpiresAt === undefined ? null : (
          <StatusLine icon="clock" testId="request-expires">
            {t('bk10.wa.expires', { name: profile.firstName, date: format.longDate(result.requestExpiresAt), time: format.time(result.requestExpiresAt) })}
          </StatusLine>
        )}

        <Button variant="tertiary" onClick={backToPage} testId="back-to-page">
          {t('bk10.back', { name: profile.displayName })}
        </Button>
      </Screen>
    );
  }
  return (
    <Screen mist top={<header class="topbar"><ProHeader professional={profile} /></header>}>
      <div class="stack">
        <Seal tone="amber" />
        <Title>{t('bk10.title', { name: profile.firstName })}</Title>
        <p class="lead" data-testid="review-reason">
          {result.status !== 'slotTaken' && result.approval === 'personal' ? t('bk10.reason.personal', { name: profile.firstName }) : t('bk10.reason.newClient', { name: profile.firstName })}
        </p>
      </div>

      {service === undefined || draft.startsAt === null ? null : (
        <section class="card" aria-labelledby="request-title">
          <h2 id="request-title" class="meta">
            {t('bk10.request')}
          </h2>
          <b class="strong section">
            <bdi>{chosen?.name ?? service.name}</bdi>
          </b>
          <p class="meta tn">{`${format.longDate(draft.startsAt)} · ${format.time(draft.startsAt)}`}</p>
        </section>
      )}

      {/* D116: the server's answer says it is a home visit (on a home-visits-only page the draft never chose it). */}
      {result.status === 'pendingApproval' && isHomeVisit(result) ? (
        <HomeVisitCard>
          <HomeAddressSend slug={profile.slug} firstName={profile.firstName} country={profile.regionCode} inboxKey={profile.inboxKey} manageToken={result.manageToken} bookingId={result.bookingId} address={draft.address} />
        </HomeVisitCard>
      ) : null}

      <StatusLine tone="success" icon="check" live="polite" title={t('bk10.sent')} testId="request-sent">
        {t('bk10.sentText', { name: profile.firstName })}
      </StatusLine>

      {result.status !== 'pendingApproval' ? null : (
        <PhotoOffer slug={profile.slug} firstName={profile.firstName} inboxKey={profile.inboxKey} manageToken={result.manageToken} bookingId={result.bookingId} />
      )}

      {/* WEB-08: the request's own link is there now, not only in the e-mail that comes with her answer. */}
      {result.status !== 'pendingApproval' ? null : (
        <section class="well stack-sm" aria-label={t('bk8.link.label')} data-testid="request-link">
          <p>{t('bk10.link.text', { name: profile.firstName })}</p>
          <PersonalLink url={`${linkBase()}/m/${result.manageToken}`} />
          <LinkButton to={manageRoute(result.manageToken)} variant="secondary" testId="view-request">
            {t('bk10.view')}
          </LinkButton>
        </section>
      )}

      {/* CROSS-SYSTEM-12: a verified request is released too when she does not answer in time. */}
      {result.status !== 'pendingApproval' || result.requestExpiresAt === undefined ? null : (
        <StatusLine icon="clock" testId="request-expires">
          {t('bk10.wa.expires', { name: profile.firstName, date: format.longDate(result.requestExpiresAt), time: format.time(result.requestExpiresAt) })}
        </StatusLine>
      )}

      <Button variant="secondary" onClick={backToPage} testId="back-to-page">
        {t('bk10.back', { name: profile.displayName })}
      </Button>
      <Footer />
    </Screen>
  );
}
