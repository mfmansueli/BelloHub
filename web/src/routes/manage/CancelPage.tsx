// Cl-6: cancel (docs/10 section 4, D11, D12, API.md 5.12). Inside the free window it is immediate and costs nothing.
// After it she can still cancel, with an honest warning that it may count as a missed appointment (and the page
// says so to the server with `acceptLateWarning`), or she is asked to message the professional, as the server's
// verdict on her policy says. The reason is optional and sent as a short key.

import type { JSX } from 'preact';
import { useEffect, useState } from 'preact/hooks';

import { api } from '../../api/client';
import type { BookingView } from '../../api/types';
import { useFormatter } from '../../app/context';
import { manageRoute, navigate } from '../../app/router';
import { isStale, markChanged } from '../../app/staleBooking';
import { Button, ExternalLink, LinkButton } from '../../components/Button';
import { ErrorNotice, Notice, Seal } from '../../components/Feedback';
import { SelectField } from '../../components/Field';
import { Footer, Screen, Title, TopBar, useDocumentTitle } from '../../components/Layout';
import { MessageButton, NoMessageNumber } from '../../components/MessagePro';
import { useI18n } from '../../i18n';
import { freeUntil, lateCancelCountsAgainst } from '../../lib/policy';
import { whatsAppUrl } from '../../lib/whatsapp';

const REASONS = [
  { value: 'conflict', key: 'cl6.reason.conflict' },
  { value: 'unwell', key: 'cl6.reason.unwell' },
  { value: 'changed', key: 'cl6.reason.changed' },
  { value: 'other', key: 'cl6.reason.other' },
] as const;

export function CancelPage({ token, booking }: { token: string; booking: BookingView }): JSX.Element | null {
  const { t } = useI18n();
  const format = useFormatter();
  const pro = booking.professional;
  const startsAt = Date.parse(booking.startsAt);
  const policy = booking.policy;
  const { actions } = booking;
  const mode = actions.cancel === 'free' ? 'free' : actions.cancel === 'allowedWithWarning' ? 'allowLate' : 'message';
  const resched = actions.reschedule;
  // D47: the warning appears only when the booking's own rule says a late cancellation counts and gives the limit
  // (getBooking sends both beside the policy; bookingView folds them in, JOURNEY-15).
  const counts = lateCancelCountsAgainst(mode === 'allowLate' ? 'allowLate' : mode === 'free' ? 'free' : 'message', policy) && typeof policy.noShowLimit === 'number';
  const cancellable = (booking.status === 'confirmed' || booking.status === 'pendingApproval') && actions.cancel !== 'unavailable';
  const [reason, setReason] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [failure, setFailure] = useState<unknown>(null);
  const [done, setDone] = useState<{ late: boolean } | null>(null);
  useDocumentTitle(mode === 'free' ? t('cl6.title.free') : mode === 'allowLate' ? t('cl6.title.late') : t('cl6.title.message', { name: pro.firstName }));

  useEffect(() => {
    if (!cancellable && done === null) navigate(manageRoute(token), true);
  }, [cancellable, token, done]);
  if (!cancellable && done === null) return null;

  const deadline = `${format.shortDate(freeUntil(startsAt, policy))} · ${format.time(freeUntil(startsAt, policy))}`;

  const cancel = async (): Promise<void> => {
    setBusy(true);
    setFailure(null);
    try {
      const response = await api.cancelBooking({ token, ...(reason === null ? {} : { reason }), ...(mode === 'allowLate' ? { acceptLateWarning: true } : {}) });
      setDone({ late: response.isLateCancellation });
    } catch (error) {
      // WEB-18: the booking changed since this page read it: Bk-9 reads it again and says so.
      if (isStale(error)) {
        markChanged(token);
        navigate(manageRoute(token), true);
        return;
      }
      setFailure(error);
    } finally {
      setBusy(false);
    }
  };

  if (done !== null) {
    const late = done.late;
    return (
      <Screen mist>
        <div class="stack">
          <Seal />
          <Title>{late ? t('cl6.done.late', { name: pro.firstName }) : t('cl6.done.free')}</Title>
          <p class="lead" data-testid="done-text">
            {late ? t('cl6.doneText.late') : t('cl6.doneText.free', { name: pro.firstName })}
            {done.late && counts ? ` ${t('cl6.doneText.counts')}` : ''}
          </p>
        </div>
        <LinkButton to={manageRoute(token, 'rebook')} testId="book-again">
          {t('cl6.bookAgain')}
        </LinkButton>
        <Footer />
      </Screen>
    );
  }

  const message = whatsAppUrl(pro.whatsappE164, t('wa.cancel', { name: pro.firstName, service: booking.service.name, date: format.dayMonth(startsAt), time: format.time(startsAt) }));
  const askMessage = whatsAppUrl(pro.whatsappE164, t('wa.reschedule', { name: pro.firstName, service: booking.service.name, date: format.dayMonth(startsAt), time: format.time(startsAt) }));
  const top = <TopBar back={manageRoute(token)} backLabel={t('cl9.back')} />;

  if (mode === 'message') {
    return (
      <Screen top={top} bar={message === null ? undefined : <MessageButton url={message} name={pro.firstName} />} help={message === null ? <NoMessageNumber name={pro.firstName} /> : undefined}>
        <div class="stack">
          <Title>{t('cl6.title.message', { name: pro.firstName })}</Title>
          <p class="lead">{t('cl6.sub.message', { name: pro.firstName, deadline })}</p>
        </div>
      </Screen>
    );
  }

  const bar = (
    <>
      {resched === 'direct' ? (
        <LinkButton to={manageRoute(token, 'reschedule')} testId="reschedule-instead">
          {t('cl6.rescheduleInstead')}
        </LinkButton>
      ) : resched === 'request' ? (
        <LinkButton to={manageRoute(token, 'reschedule')} testId="reschedule-instead">
          {t('cl6.askInstead')}
        </LinkButton>
      ) : askMessage === null ? null : (
        <ExternalLink href={askMessage} variant="secondary" testId="message-resched">
          {t('cl6.messageResched', { name: pro.firstName })}
        </ExternalLink>
      )}
      {/* D107/D109: the destructive level, never the primary; "Reschedule instead" above it is the one primary. */}
      <Button variant="destructive" busy={busy} onClick={() => { void cancel(); }} testId="confirm-cancel">
        {mode === 'free' ? t('cl6.confirm.free') : t('cl6.confirm.late')}
      </Button>
    </>
  );

  return (
    <Screen top={top} bar={bar}>
      <div>
        <Title>{mode === 'free' ? t('cl6.title.free') : t('cl6.title.late')}</Title>
        <p class="lead">{mode === 'free' ? t('cl6.sub.free', { deadline }) : t('cl6.sub.late', { name: pro.firstName, deadline })}</p>
      </div>

      {counts ? (
        <Notice kind="warning" icon="alert" title={t('cl6.warn.title')} testId="counts-warning">
          {t('cl6.warn.text', { name: pro.firstName, count: policy.noShowLimit ?? 0 })}
          {resched === 'message' ? '' : ` ${t('cl6.warn.instead')}`}
        </Notice>
      ) : null}

      <section class="card" aria-label={t('bk8.summary')}>
        <b class="strong section">
          <bdi>{booking.service.name}</bdi>
        </b>
        <p class="meta">{format.minutes(booking.durationMinutes)}</p>
        <p class="meta tn">{`${format.weekdayDate(startsAt)} · ${format.time(startsAt)}`}</p>
      </section>

      {/* Four fixed reasons, one optional choice: the native picker, as the app's menu rows (D108/D109). */}
      <SelectField
        label={t('cl6.why')}
        value={reason ?? ''}
        emptyLabel={t('cl6.reason.none')}
        options={REASONS.map((option) => ({ value: option.value, label: t(option.key) }))}
        onChange={(value) => { setReason(value === '' ? null : value); }}
        optional
        hint={t('cl6.whyHint', { name: pro.firstName })}
        testId="reason"
      />

      <ErrorNotice error={failure} />
    </Screen>
  );
}
