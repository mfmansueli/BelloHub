// Bk-1: the professional's public page (docs/10 section 2). Profile, credentials, services, her rules, "Already
// booked? Find my appointment", and the notice when she has paused online booking, for everyone or (JOURNEY-08, a
// returning browser) for this client only.

import type { JSX } from 'preact';
import { useEffect, useRef, useState } from 'preact/hooks';

import type { PublicProfile } from '../../api/types';
import { useFormatter } from '../../app/context';
import { navigate, slugRoute } from '../../app/router';
import { bookingStore, dispatchBooking } from '../../app/booking/store';
import { prefetchChoice, prefetchSlots } from '../../app/booking/slotsPrefetch';
import { priceText } from '../../app/booking/priceText';
import { servicePrice } from '../../app/booking/summary';
import { heroPlace } from '../../app/booking/where';
import { pageIdentity } from '../../app/booking/identity';
import { Button, Link, LinkButton } from '../../components/Button';
import { Icon } from '../../components/Icon';
import { PlaceCard } from '../../components/PlaceCard';
import { Avatar, Screen, useDocumentTitle } from '../../components/Layout';
import { Notice, StatusLine } from '../../components/Feedback';
import { pickNotice } from '../../lib/noticeLevels';
import { LanguageChooser } from '../../components/LanguageSheet';
import { LegalDocumentView } from '../../components/Legal';
import { RuleList, useRules } from '../../components/RuleList';
import { Sheet } from '../../components/Sheet';
import { MessageButton, NoMessageNumber } from '../../components/MessagePro';
import { Words } from '../../components/Words';
import { useFitTitle } from '../../components/useFitTitle';
import { useI18n } from '../../i18n';
import { whatsAppUrl } from '../../lib/whatsapp';
import { useBookingGate } from './bookingGate';

export function BookingHome({ profile }: { profile: PublicProfile }): JSX.Element {
  const { t } = useI18n();
  const format = useFormatter();
  const [credentialsOpen, setCredentialsOpen] = useState(false);
  const [noticeOpen, setNoticeOpen] = useState(false);
  const rules = useRules(profile.rules, profile);
  // D119: the business name leads when she has one (identity.ts owns the order).
  const identity = pageIdentity(profile);
  useDocumentTitle(identity.documentTitle);
  const titleRef = useRef<HTMLHeadingElement>(null);
  const subtitleRef = useRef<HTMLParagraphElement>(null);
  useFitTitle(titleRef, identity.title);
  useFitTitle(subtitleRef, identity.subtitle ?? '');

  const accepting = profile.booking.acceptingBookings;
  // WEB-19: a page with no service to book shows that calmly, with a way to message her, never an empty list.
  const bookable = accepting && profile.services.length > 0;
  // JOURNEY-08: paused for this browser's own client. The services stay open behind "Booking for someone else?": the
  // device's client may be booking for another person, and createBooking decides for the phone typed on Bk-5.
  const gate = useBookingGate(profile);
  const pausedForYou = bookable && gate !== null;

  // A page with one service: the free times she will see two screens later are already certain, so ask for them now
  // (slotsPrefetch.ts). With several services the service step asks once she picks one.
  useEffect(() => {
    if (profile.services.length !== 1) return;
    const { draft } = bookingStore(profile.slug, profile.regionCode).get();
    const choice = prefetchChoice(profile, draft);
    if (choice !== null) prefetchSlots(profile, choice, draft);
  }, [profile]);
  const credentials = profile.credentials;
  // D116: her city, or that she visits clients at home (and where); one rule owns the wording (where.ts).
  const place = heroPlace(profile);

  // D125: one notice under her name. The whole page paused comes first, then booking paused for this client (both
  // cards: she cannot book), then the line that a first booking waits for her yes.
  const notice = pickNotice([
    { key: 'paused', level: 3, when: !accepting },
    { key: 'pausedForYou', level: 3, when: pausedForYou },
    { key: 'approval', level: 1, when: accepting && profile.booking.requiresApproval },
  ]);
  const pauseText =
    profile.booking.pausedUntil === undefined
      ? t('bk1.paused.unsure')
      : t('bk1.paused.back', { date: format.longDate(profile.booking.pausedUntil), name: profile.firstName });
  const message = whatsAppUrl(profile.whatsappE164, t(pausedForYou ? 'wa.blocked' : 'wa.hello', { name: profile.firstName }));

  // When she cannot book here and there is no number to message, the calm line sits in the one help slot.
  const noNumber = message === null && (!accepting || pausedForYou);
  const bar = bookable && !pausedForYou ? (
    <LinkButton to={slugRoute(profile.slug, 'service')} testId="book">
      {t('bk1.book')}
    </LinkButton>
  ) : message === null ? undefined : (
    <MessageButton url={message} name={profile.firstName} />
  );

  return (
    <Screen mist bar={bar} help={noNumber ? <NoMessageNumber name={profile.firstName} /> : undefined} footer>
      <LanguageChooser offered={profile.locales} />

      <div class="hero-head">
        <Avatar name={profile.displayName} id={profile.slug} photo={profile.photo} size="lg" />
        <h1 ref={titleRef} id="page-title" class="title" tabIndex={-1}>
          <bdi>{identity.title}</bdi>
        </h1>
        {identity.subtitle === null ? null : (
          <p ref={subtitleRef} class="lead hero-sub" data-testid="hero-subtitle">
            <bdi>{identity.subtitle}</bdi>
          </p>
        )}
        {place === null ? null : (
          <p class="meta hero-place" data-testid="hero-place">
            <Icon name={place.icon} />
            <span>{place.key === null ? <bdi>{place.params['city']}</bdi> : <Words id={place.key} params={place.params} />}</span>
          </p>
        )}
        {profile.bio === undefined || profile.bio === '' ? null : (
          <p class="lead bio">
            {profile.bio}
          </p>
        )}
      </div>

      {notice === 'paused' ? (
        <Notice title={t('bk1.paused.title', { name: profile.firstName })} live="polite" testId="paused">
          {pauseText}
        </Notice>
      ) : null}
      {notice === 'pausedForYou' ? (
        <Notice title={t('bk10.blocked.title')} live="polite" testId="paused-for-you">
          {t('bk10.blocked.text', { name: profile.firstName })}
        </Notice>
      ) : null}
      {notice === 'pausedForYou' ? (
        <Link to={slugRoute(profile.slug, 'service')} class="list-row well" testId="book-someone-else">
          <span class="grow strong">{t('bk1.someoneElse')}</span>
          <Icon name="chevron" class="icon-quiet" />
        </Link>
      ) : null}

      {notice === 'approval' ? (
        <StatusLine icon="info" testId="approval">
          {t('bk1.approval', { name: profile.firstName })}
        </StatusLine>
      ) : null}

      {credentials.length === 0 ? null : (
        <button type="button" class="card list-row" onClick={() => { setCredentialsOpen(true); }} aria-haspopup="dialog" data-testid="credentials-open">
          <span class="grow">
            <b class="strong">{t('bk1.credentials')}</b>
            <span class="sub">
              {t('bk1.credentialsCount', { count: credentials.length, name: profile.firstName })}
            </span>
          </span>
          <Icon name="chevron" class="icon-quiet" />
        </button>
      )}

      {profile.location === undefined ? null : <PlaceCard location={profile.location} />}

      <section aria-labelledby="services-title">
        <h2 id="services-title" class="section">
          {t('bk1.services')}
        </h2>
        {profile.services.length === 0 ? (
          <p class="well mt-sm" data-testid="no-services">{t('bk1.noServices', { name: profile.firstName })}</p>
        ) : null}
        <ul class="card card-flush list mt-sm" data-testid="services" hidden={profile.services.length === 0}>
          {profile.services.map((service) => (
            <li key={service.id}>
              <button
                type="button"
                class="list-row"
                data-testid={`service-${service.id}`}
                disabled={!accepting}
                onClick={() => {
                  dispatchBooking(profile.slug, profile.regionCode, { type: 'preselect', serviceId: service.id });
                  navigate(slugRoute(profile.slug, 'service'));
                }}
              >
                <span class="grow">
                  <bdi class="strong">{service.name}</bdi>
                  <span class="sub">{format.minutes(service.durationMinutes)}</span>
                </span>
                <span class="end">{priceText(servicePrice(service), format, t)}</span>
              </button>
            </li>
          ))}
        </ul>
      </section>

      {rules.lines.length === 0 ? null : (
        <section class="card" aria-labelledby="rules-title">
          <h2 id="rules-title" class="strong">
            {t('bk1.rules')}
          </h2>
          <div class="mt-sm">
            <RuleList lines={rules.lines} lang={rules.lang} />
          </div>
        </section>
      )}

      <Link to={slugRoute(profile.slug, 'find')} class="list-row well" testId="find-link">
        <span class="grow strong">{t('bk1.find')}</span>
        <Icon name="chevron" class="icon-quiet" />
      </Link>

      <p class="center">
        <Button variant="tertiary" inline onClick={() => { setNoticeOpen(true); }} testId="notice-open">
          {t('legal.noticeLink')}
        </Button>
      </p>

      <Sheet open={credentialsOpen} onClose={() => { setCredentialsOpen(false); }} title={t('bk1.credentials')} testId="credentials-sheet">
        <ul class="card card-flush list mt-sm">
          {credentials.map((item, index) => (
            <li key={index} class="list-row">
              <Icon name="shield" />
              <span class="grow">
                <bdi class="strong">{item.title}</bdi>
                <span class="sub">
                  <bdi>{[item.institution, item.year === undefined ? undefined : format.plain(item.year)].filter(Boolean).join(' · ')}</bdi>
                </span>
              </span>
            </li>
          ))}
        </ul>
      </Sheet>
      <Sheet open={noticeOpen} onClose={() => { setNoticeOpen(false); }} title={t('legal.noticeLink')} testId="notice-sheet">
        <LegalDocumentView document="client-notice" professionalName={profile.displayName} />
      </Sheet>
    </Screen>
  );
}
