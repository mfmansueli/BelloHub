// Bk-9: the management page, opened from the personal link (docs/10 section 4). Right under the booking it says
// "Change or cancel" with the two actions (owner, 2026-10-11: the link must lead straight to changing or cancelling;
// it arrives in her WhatsApp message and e-mails), then only the other actions her policy allows at this moment: confirm she is coming, tell the professional she is running late,
// reschedule (directly, by request, or by message), cancel (free, or late with an honest warning, or by message),
// add to calendar, read the rules, message her. Which actions show is the SERVER's verdict (`actions` of API.md
// 5.11, evaluated from the policy stored on the booking and the server clock); lib/policy.ts only words the
// deadline. The server refuses anything the policy does not allow anyway.

import type { JSX } from 'preact';
import { useRef, useState } from 'preact/hooks';

import { api } from '../../api/client';
import type { BookingView } from '../../api/types';
import { useFormatter } from '../../app/context';
import { isStale, markChanged, wasChanged } from '../../app/staleBooking';
import { manageRoute, slugRoute, type Route } from '../../app/router';
import { Button, ExternalLink, Link, LinkButton } from '../../components/Button';
import { CalendarSheet } from '../../components/CalendarSheet';
import { ErrorNotice, Notice, StatusChip, StatusLine, type StatusKind } from '../../components/Feedback';
import { pickNotice } from '../../lib/noticeLevels';
import { Chip } from '../../components/Choices';
import { Icon } from '../../components/Icon';
import { Screen, Title, TopBar, Avatar, useDocumentTitle } from '../../components/Layout';
import { HomeVisitCard, PlaceCard } from '../../components/PlaceCard';
import { isHomeVisit } from '../../app/booking/where';
import { BookingRules } from '../../components/BookingRules';
import { TextField } from '../../components/Field';
import { PhoneConfirmField } from '../../components/phone/PhoneConfirmField';
import { PhoneField } from '../../components/phone/PhoneField';
import { useI18n } from '../../i18n';
import { pageUrl } from '../../lib/config';
import { isEmail } from '../../lib/email';
import { focusFirstInvalid } from '../../lib/focusInvalid';
import { checkCurrentPhone } from '../../lib/phone/checkPhone';
import { toPhoneCountry } from '../../lib/phone/countries';
import { emptyPhone } from '../../lib/phone/entry';
import { phoneErrorText } from '../../lib/phone/errorText';
import { freeUntil, reschedulesLeft } from '../../lib/policy';
import { forgetDeviceLocally, storedDeviceToken } from '../../lib/trustedDevice';
import { whatsAppUrl } from '../../lib/whatsapp';

const LATE_MINUTES = [10, 15, 20, 30] as const;

export function serverClock(booking: BookingView): () => number {
  const skew = Date.parse(booking.serverTime) - Date.now();
  return () => Date.now() + (Number.isFinite(skew) ? skew : 0);
}

/** A request the professional has not answered yet. */
export function openRequest(booking: BookingView): { requestedStart: string } | undefined {
  return booking.pendingReschedule?.status === 'pending' ? booking.pendingReschedule : undefined;
}

/** CROSS-SYSTEM-09: the last change she was asked for and could not make; the visit stays where it was. */
export function declinedRequest(booking: BookingView): { requestedStart: string } | undefined {
  return booking.pendingReschedule?.status === 'declined' ? booking.pendingReschedule : undefined;
}

/** JOURNEY-04: a visit that took place, as she closed it in her app; the clock alone never says so. */
export function isCompleted(booking: BookingView): boolean {
  return booking.status === 'completed';
}

/** A visit whose time is over: closed as completed, or still confirmed because she has not closed it yet. */
export function isOver(booking: BookingView): boolean {
  return isCompleted(booking) || (booking.status === 'confirmed' && booking.phase === 'past');
}

function statusOf(booking: BookingView, attending: boolean): { kind: StatusKind; key: string } {
  if (openRequest(booking) !== undefined && booking.status === 'confirmed') return { kind: 'pending', key: 'bk9.status.changeRequested' };
  switch (booking.status) {
    case 'completed':
      return { kind: 'done', key: 'bk9.status.completed' };
    case 'confirmed':
      if (booking.phase === 'past') return { kind: 'done', key: 'bk9.status.past' };
      return attending || booking.clientConfirmedAt !== undefined ? { kind: 'confirmed', key: 'bk9.status.willBeThere' } : { kind: 'confirmed', key: 'bk9.status.confirmed' };
    case 'pendingApproval':
      return { kind: 'pending', key: 'bk9.status.pending' };
    case 'cancelledByClient':
      return { kind: 'done', key: 'bk9.status.cancelled' };
    case 'cancelledByPro':
      return { kind: 'attention', key: 'bk9.status.cancelledByPro' };
    case 'declined':
      return { kind: 'attention', key: 'bk9.status.declined' };
    case 'noShow':
      return { kind: 'attention', key: 'bk9.status.noShow' };
  }
}

interface Props {
  readonly token: string;
  readonly booking: BookingView;
  /** Reads the booking again (WEB-18: after an action found it changed). */
  readonly reload?: () => void;
}

export function ManagePage({ token, booking, reload }: Props): JSX.Element {
  const { t, locale } = useI18n();
  const format = useFormatter();
  const pro = booking.professional;
  const now = serverClock(booking)();
  const startsAt = Date.parse(booking.startsAt);
  const endsAt = Date.parse(booking.endsAt);
  const policy = booking.policy;
  const [email, setEmail] = useState('');
  const [confirmEmail, setConfirmEmail] = useState('');
  const [phone, setPhone] = useState(emptyPhone(toPhoneCountry(pro.regionCode)));
  const [confirmPhone, setConfirmPhone] = useState('');
  // What is on the screen now, read again after the number was checked.
  const contact = useRef({ phone, confirmPhone, email, confirmEmail });
  contact.current = { phone, confirmPhone, email, confirmEmail };
  const confirming = useRef(false);
  const [fieldErrors, setFieldErrors] = useState<{
    email?: string;
    confirmEmail?: string;
    phone?: string;
    confirmPhone?: string;
  }>({});
  const [calendarOpen, setCalendarOpen] = useState(false);
  const [attend, setAttend] = useState<'yes' | 'no' | null>(null);
  // WEB-12: "Will you be there?" asks only for a contact the booking does not hold yet (each still typed twice).
  const known = booking.contact ?? { hasEmail: false, hasPhone: false };
  const [late, setLate] = useState<number | null>(booking.lateByMinutes ?? null);
  const [busy, setBusy] = useState(false);
  // The late chip whose report is on its way (its spinner); the others wait with it.
  const [sendingLate, setSendingLate] = useState<number | null>(null);
  const [failure, setFailure] = useState<unknown>(null);
  // WEB-18: an action here or on Cl-6 / Cl-9 found the booking changed; the page shows it as it is now.
  const [changed, setChanged] = useState(() => wasChanged(token));
  const stale = (error: unknown): boolean => {
    if (!isStale(error)) return false;
    markChanged(token);
    setChanged(true);
    setFailure(null);
    reload?.();
    return true;
  };
  useDocumentTitle(t('bk9.title'));

  const status = statusOf(booking, attend === 'yes');
  const active = (booking.status === 'confirmed' || booking.status === 'pendingApproval') && booking.phase !== 'past' && now < endsAt;
  const gone = booking.status === 'cancelledByClient' || booking.status === 'cancelledByPro' || booking.status === 'declined';
  // WEB-06: a visit that is over (done or missed) leads to the next one, with her details kept (Cl-3).
  const missed = booking.status === 'noShow';
  // D116: the server says it is a home visit; then her address never shows here, nor in the calendar entry.
  const home = isHomeVisit(booking);
  const place = pro.city ?? pro.timeZoneID.split('/').at(-1)?.replace(/_/g, ' ') ?? pro.timeZoneID;

  const { actions } = booking;
  const cancel = actions.cancel;
  const resched = actions.reschedule;
  const left = reschedulesLeft(policy, booking.rescheduleCount);
  const deadline = `${format.shortDate(freeUntil(startsAt, policy))} · ${format.time(freeUntil(startsAt, policy))}`;
  const dateAndTime = { date: format.dayMonth(startsAt), time: format.time(startsAt) };
  const message = (key: string): string | null => whatsAppUrl(pro.whatsappE164, t(key, { name: pro.firstName, service: booking.service.name, ...dateAndTime }));

  const showAttend = actions.canConfirmPresence && booking.clientConfirmedAt === undefined && openRequest(booking) === undefined;
  const showLate = actions.canReportLate && now <= endsAt;

  const attendNow = async (): Promise<void> => {
    const hasPhone = (): boolean => contact.current.phone.text.trim() !== '' || contact.current.confirmPhone.trim() !== '';
    const checked = hasPhone() ? await checkCurrentPhone(() => ({ entry: contact.current.phone, confirm: contact.current.confirmPhone })) : null;
    // Read after the wait: what is on the screen now is what is judged and sent.
    const now = contact.current;
    const errors: {
      email?: string;
      confirmEmail?: string;
      phone?: string;
      confirmPhone?: string;
    } = {};

    const trimmedEmail = now.email.trim().toLowerCase();
    const trimmedConfirmEmail = now.confirmEmail.trim().toLowerCase();
    const hasEmail = trimmedEmail.length > 0 || trimmedConfirmEmail.length > 0;

    if (hasEmail) {
      if (!trimmedEmail || !isEmail(trimmedEmail)) {
        errors.email = t('bk5.err.email');
      }
      if (!trimmedConfirmEmail || trimmedEmail !== trimmedConfirmEmail) {
        errors.confirmEmail = t('bk9.attend.err.emailMismatch');
      }
    }

    let phoneE164: string | undefined;
    // The phone is optional: cleared while it was checked, there is none to send.
    if (checked !== null && hasPhone()) {
      if (checked.ok) phoneE164 = checked.e164;
      else errors[checked.field === 'phone' ? 'phone' : 'confirmPhone'] = phoneErrorText(t, locale, checked, now.phone.country);
    }

    setFieldErrors(errors);
    if (Object.keys(errors).length > 0) {
      focusFirstInvalid();
      return;
    }

    setFailure(null);
    try {
      const clientPayload: { email?: string; phone?: string } = {};
      if (trimmedEmail) clientPayload.email = trimmedEmail;
      if (phoneE164 !== undefined) clientPayload.phone = phoneE164;
      await api.confirmPresence(token, Object.keys(clientPayload).length > 0 ? clientPayload : undefined);
      setAttend('yes');
    } catch (error) {
      if (!stale(error)) setFailure(error);
    }
  };

  const confirmPresence = (): void => {
    if (confirming.current) return;
    confirming.current = true;
    setBusy(true);
    void attendNow().finally(() => {
      confirming.current = false;
      setBusy(false);
    });
  };

  const reportLate = async (minutes: number): Promise<void> => {
    // WEB-19: one report at a time, and the time she already sent is not sent again.
    if (busy || minutes === late) return;
    setBusy(true);
    setSendingLate(minutes);
    setFailure(null);
    try {
      const response = await api.reportLate(token, minutes);
      setLate(response.lateByMinutes);
    } catch (error) {
      if (!stale(error)) setFailure(error);
    } finally {
      setBusy(false);
      setSendingLate(null);
    }
  };

  const resSub = ((): string => {
    if (resched === 'message' || resched === 'unavailable') return t('bk9.reschedule.message', { name: pro.firstName });
    if (resched === 'request') return t('bk9.reschedule.request', { name: pro.firstName });
    return left === null ? t('bk9.reschedule.direct') : t('bk9.reschedule.directLimit', { count: left });
  })();
  const cancelSub = ((): string => {
    if (cancel === 'free') return t('bk9.cancel.free', { deadline });
    if (cancel === 'askByMessage' || cancel === 'unavailable') return t('bk9.cancel.message', { name: pro.firstName });
    // D47: only a consequence the policy states is worded. The published policy has no "counts as missed" field, so
    // the line says what is certain (the free period ended, the professional is told) and nothing more.
    return policy.lateCancelCounts === true ? t('bk9.cancel.lateCounts', { name: pro.firstName }) : t('bk9.cancel.late', { name: pro.firstName });
  })();

  const row = (title: string, sub: string | null, content: { to: Route | string } | { href: string | null } | { onClick: () => void }, options: { danger?: boolean; testId: string }): JSX.Element => {
    const inner = (
      <>
        <span class="grow">
          <b>{title}</b>
          {sub === null ? null : <span class="sub">{sub}</span>}
        </span>
        <Icon name="chevron" class="icon-quiet" />
      </>
    );
    const klass = `list-row${options.danger === true ? ' row-danger' : ''}`;
    if ('to' in content) return <Link to={content.to} class={klass} testId={options.testId}>{inner}</Link>;
    if ('href' in content) {
      // D62-1: a "message her" row without her WhatsApp number says so instead of being a dead row with a chevron.
      return content.href === null ? (
        <span class="list-row" data-testid={`${options.testId}-no-number`}>
          <span class="grow">
            <b>{title}</b>
            <span class="sub">{t('common.noMessageNumber', { name: pro.firstName })}</span>
          </span>
        </span>
      ) : (
        <ExternalLink href={content.href} class={klass} testId={options.testId}>
          {inner}
        </ExternalLink>
      );
    }
    return <button type="button" class={klass} onClick={content.onClick} data-testid={options.testId}>{inner}</button>;
  };

  // "Questions? Message her" is this page's help, so it sits in the one help slot (Layout.tsx, WCAG 3.2.6).
  const helloUrl = message('wa.hello');
  const questions =
    helloUrl === null ? undefined : (
      <ExternalLink href={helloUrl} class="card list-row" testId="message-pro">
        <Avatar name={pro.displayName} id={pro.slug} photo={pro.photo} />
        <span class="grow">
          <b class="strong">{t('bk9.questions', { name: pro.firstName })}</b>
          <span class="sub">{t('bk9.messageWa')}</span>
        </span>
        <Icon name="chevron" class="icon-quiet" />
      </ExternalLink>
    );

  return (
    <Screen top={<TopBar back={slugRoute(pro.slug)} backLabel={t('bk11.page', { name: pro.displayName })} />} help={questions} footer>
      <div class="stack-sm">
        <Title>{t('bk9.title')}</Title>
        <div>
          <StatusChip kind={status.kind}>
            <span data-testid="status">{t(status.key)}</span>
          </StatusChip>
        </div>
      </div>

      {/* D125: one notice under the title. Her last step not going through (a card) comes first; then the move she
          asked for, then the one that was declined (lines). JOURNEY-16: a request is about a visit still to come; over
          a canceled or past one it says nothing true. */}
      {((asked, declined) => {
        const top = pickNotice([
          { key: 'changed', level: 3, when: changed },
          { key: 'asked', level: 1, when: asked !== undefined && active },
          { key: 'declined', level: 1, when: declined !== undefined && active },
        ]);
        const when = (start: string): string => `${format.weekdayDate(start)} · ${format.time(start)}`;
        if (top === 'changed') {
          return (
            <Notice icon="alert" live="polite" title={t('bk9.changed.title')} testId="changed">
              {t('bk9.changed.text')}
            </Notice>
          );
        }
        if (top === 'asked' && asked !== undefined) {
          return (
            <StatusLine tone="warning" icon="clock" testId="asked-move">
              {t('bk9.askedMove', { when: when(asked.requestedStart), name: pro.firstName })}
            </StatusLine>
          );
        }
        if (top === 'declined' && declined !== undefined) {
          return (
            <StatusLine icon="info" testId="declined-move">
              {t('bk9.declinedMove', { when: when(declined.requestedStart), name: pro.firstName })}
            </StatusLine>
          );
        }
        return null;
      })(openRequest(booking), declinedRequest(booking))}

      <section class="card" aria-label={t('bk8.summary')} data-testid="booking-card">
        <p class="meta strong">{format.weekdayDate(startsAt)}</p>
        <p class="moment tn" data-testid="start-time">{format.time(startsAt)}</p>
        <p class="meta tn">{t('bk9.zone', { end: format.time(endsAt), place })}</p>
        <hr class="rule" />
        <b class="strong section">
          <bdi>{[booking.service.name, ...booking.addOns.map((addOn) => addOn.name)].join(' + ')}</bdi>
        </b>
        <p class="meta">
          {t('bk9.with', { name: pro.displayName, meta: format.minutes(booking.durationMinutes) })}
        </p>
        {booking.guestCount > 0 ? <p class="meta">{t('bk8.guest.unnamed', { count: booking.guestCount })}</p> : null}
      </section>

      {active ? (
        <section class="stack-sm" aria-labelledby="change-title" data-testid="change-or-cancel">
          <h2 id="change-title" class="strong">
            {t('bk9.changeOrCancel')}
          </h2>
          <ul class="card card-flush list" data-testid="actions">
            {booking.status === 'confirmed' ? (
              <li>
                {row(
                  t('bk9.reschedule'),
                  resSub,
                  resched === 'direct' || resched === 'request' ? { to: manageRoute(token, 'reschedule') } : { href: message('wa.reschedule') },
                  { testId: 'reschedule' },
                )}
              </li>
            ) : null}
            <li>
              {row(t('bk9.cancel'), cancelSub, cancel === 'free' || cancel === 'allowedWithWarning' ? { to: manageRoute(token, 'cancel') } : { href: message('wa.cancel') }, { danger: true, testId: 'cancel' })}
            </li>
          </ul>
          <StatusLine tone={cancel === 'free' ? 'neutral' : 'warning'} icon="clock" testId="policy-note">
            {cancel === 'free' ? t('bk9.note.free', { deadline }) : t('bk9.note.late', { deadline })}
          </StatusLine>
        </section>
      ) : null}

      {gone ? null : home ? <HomeVisitCard professional={pro} /> : booking.location === undefined ? null : <PlaceCard location={booking.location} />}

      {booking.status === 'pendingApproval' ? (
        <StatusLine tone="warning" icon="clock" title={t('bk10.title', { name: pro.firstName })} testId="pending">
          {t('bk9.pending.text', { name: pro.firstName })}
        </StatusLine>
      ) : null}

      {showAttend && attend === null ? (
        <section class="card stack-sm" aria-labelledby="attend-title" data-testid="attend">
          <h2 id="attend-title" class="strong">{t('bk9.attend.title')}</h2>
          <p class="meta">{t('bk9.attend.text', { name: pro.firstName })}</p>
          {known.hasEmail && known.hasPhone ? null : (
            <div class="stack-sm">
              {known.hasEmail ? null : (
                <>
                  <TextField
                    label={t('bk5.email')}
                    type="email"
                    inputMode="email"
                    autoComplete="email"
                    value={email}
                    optional
                    error={fieldErrors.email}
                    testId="attend-email"
                    onInput={(v) => {
                      setEmail(v);
                      setFieldErrors((prev) => ({ ...prev, email: undefined }));
                    }}
                  />
                  <TextField
                    label={t('bk9.attend.confirmEmail')}
                    type="email"
                    inputMode="email"
                    autoComplete="email"
                    value={confirmEmail}
                    optional
                    error={fieldErrors.confirmEmail}
                    testId="attend-confirm-email"
                    onInput={(v) => {
                      setConfirmEmail(v);
                      setFieldErrors((prev) => ({ ...prev, confirmEmail: undefined }));
                    }}
                  />
                </>
              )}
              {known.hasPhone ? null : (
                <>
                  <PhoneField
                    label={t('bk5.phone')}
                    value={phone}
                    suggested={pro.regionCode}
                    error={fieldErrors.phone}
                    testId="attend-phone"
                    onChange={(next) => {
                      setPhone(next);
                      setFieldErrors((prev) => ({ ...prev, phone: undefined }));
                    }}
                  />
                  <PhoneConfirmField
                    label={t('bk9.attend.confirmPhone')}
                    value={confirmPhone}
                    country={phone.country}
                    optional
                    error={fieldErrors.confirmPhone}
                    testId="attend-confirm-phone"
                    onChange={(v) => {
                      setConfirmPhone(v);
                      setFieldErrors((prev) => ({ ...prev, confirmPhone: undefined }));
                    }}
                  />
                </>
              )}
            </div>
          )}
          <div class="row-flex">
            <Button inline busy={busy} onClick={confirmPresence} testId="attend-yes">{t('bk9.attend.yes')}</Button>
            <Button inline variant="secondary" onClick={() => { setAttend('no'); }} testId="attend-no">{t('bk9.attend.no')}</Button>
          </div>
        </section>
      ) : null}
      {attend === 'yes' ? (
        <StatusLine tone="success" icon="check" live="polite" title={t('bk9.attend.thanks')} testId="attend-thanks">
          {t('bk9.attend.thanksText', { name: pro.firstName })}
        </StatusLine>
      ) : null}
      {attend === 'no' ? (
        <StatusLine icon="info" live="polite" title={t('bk9.attend.noTitle')} testId="attend-no-text">
          {t('bk9.attend.noText', { name: pro.firstName })}
        </StatusLine>
      ) : null}

      {showLate ? (
        <section class="card stack-sm" aria-labelledby="late-title" data-testid="late">
          <h2 id="late-title" class="strong">{late === null ? t('bk9.late.title') : t('bk9.late.knows', { name: pro.firstName })}</h2>
          <p class="meta" aria-live="polite">
            {late === null
              ? t('bk9.late.text', { name: pro.firstName, minutes: format.minutes(policy.graceMinutes) })
              : late <= policy.graceMinutes
                ? t('bk9.late.held', { minutes: format.minutes(late), time: format.time(startsAt) })
                : t('bk9.late.over', { grace: format.minutes(policy.graceMinutes) })}
          </p>
          <div class="chips" role="group" aria-label={t('bk9.late.title')}>
            {LATE_MINUTES.map((minutes) => (
              <Chip key={minutes} pressed={late === minutes} disabled={busy} busy={sendingLate === minutes} testId={`late-${minutes}`} onToggle={() => { void reportLate(minutes); }}>
                {format.minutes(minutes)}
              </Chip>
            ))}
          </div>
        </section>
      ) : null}

      <ErrorNotice error={failure} />

      {gone ? (
        <section class="card stack-sm" data-testid="cancelled">
          <h2 class="strong">{booking.status === 'declined' ? t('bk9.declinedTitle') : t('bk9.cancelledTitle')}</h2>
          <p class="meta">{booking.status === 'cancelledByClient' ? t('bk9.cancelledText', { name: pro.firstName }) : t('bk9.cancelledByProText', { name: pro.firstName })}</p>
          <LinkButton to={manageRoute(token, 'rebook')} testId="book-again">
            {t('bk9.bookAgain')}
          </LinkButton>
        </section>
      ) : null}

      {missed ? (
        <section class="card stack-sm" data-testid="missed">
          <h2 class="strong">{t('bk9.missedTitle')}</h2>
          <p class="meta">{t('bk9.missedText')}</p>
          <LinkButton to={manageRoute(token, 'rebook')} testId="book-again">
            {t('bk9.bookAgain')}
          </LinkButton>
        </section>
      ) : null}

      {active ? (
        <ul class="card card-flush list" data-testid="calendar-actions">
          <li>{row(t('cal.add'), null, { onClick: () => { setCalendarOpen(true); } }, { testId: 'add-calendar' })}</li>
        </ul>
      ) : null}

      {isCompleted(booking) ? (
        <Link to={manageRoute(token, 'checkin')} class="card list-row" testId="checkin-link">
          <span class="grow">
            <b class="strong">{t('bk9.checkin.title')}</b>
            <span class="sub">{t('bk9.checkin.text', { name: pro.firstName })}</span>
          </span>
          <Icon name="chevron" class="icon-quiet" />
        </Link>
      ) : null}

      {isOver(booking) ? (
        <section class="card stack-sm" aria-labelledby="next-title" data-testid="book-next">
          <h2 id="next-title" class="strong">{t('bk9.next.title')}</h2>
          <p class="meta">{t('bk9.next.text')}</p>
          <LinkButton to={manageRoute(token, 'rebook')} testId="book-again">
            {t('cl2.bookAgain')}
          </LinkButton>
        </section>
      ) : null}

      {active && booking.intakeRequired ? (
        <Link to={manageRoute(token, 'form')} class="card list-row" testId="health-form">
          <span class="grow">
            <b class="strong">{t('bk8.form.title')}</b>
            <span class="sub">{t('bk8.form.text', { name: pro.firstName })}</span>
          </span>
          <Icon name="chevron" class="icon-quiet" />
        </Link>
      ) : null}

      {active ? <BookingRules policy={policy} professionalFirstName={pro.firstName} /> : null}

      <p class="center">
        <LinkButton to={manageRoute(token, 'data')} variant="link" testId="my-data">
          {t('bk9.myData')}
        </LinkButton>
      </p>
      <ForgetDevice slug={booking.slug} />
      <CalendarSheet
        open={calendarOpen}
        onClose={() => { setCalendarOpen(false); }}
        booking={{ bookingId: booking.bookingId, startsAt: booking.startsAt, endsAt: booking.endsAt, serviceNames: [booking.service.name, ...booking.addOns.map((addOn) => addOn.name)], professional: { displayName: pro.displayName, city: pro.city }, place: home ? undefined : booking.location, atClientHome: home }}
        pageUrl={pageUrl(pro.slug)}
      />
    </Screen>
  );
}

/**
 * "Forget this device" (API.md 5.18): shown only when this browser keeps a trusted-device token for her page. The token
 * is dropped here at once and on the server as well as the network allows; either way the next booking asks for a code.
 */
function ForgetDevice({ slug }: { slug: string }): JSX.Element | null {
  const { t } = useI18n();
  const [stored] = useState(() => storedDeviceToken(slug));
  const [forgotten, setForgotten] = useState(false);
  if (stored === null) return null;
  if (forgotten) {
    return (
      <StatusLine tone="success" icon="check" live="polite" testId="device-forgotten">
        {t('bk9.device.forgotten')}
      </StatusLine>
    );
  }
  return (
    <p class="center stack-sm" data-testid="forget-device-row">
      <span class="meta">{t('bk9.device.text')}</span>
      <Button
        variant="link"
        testId="forget-device"
        onClick={() => {
          forgetDeviceLocally(slug);
          setForgotten(true);
          api.forgetDevice(stored).catch(() => undefined);
        }}
      >
        {t('bk9.device.forget')}
      </Button>
    </p>
  );
}
