// Bk-11: "Find my appointment". She types the e-mail she booked with, receives a code (so only she can open it),
// and sees her upcoming bookings with this professional, each one opening its personal link. The answer is the same
// whether or not that e-mail is a client until she has proved she holds it (docs/10 section 10, D46).

import type { JSX } from 'preact';
import { useState } from 'preact/hooks';

import { api } from '../../api/client';
import type { FoundBooking, PublicProfile } from '../../api/types';
import { useFormatter } from '../../app/context';
import { manageRoute, slugRoute } from '../../app/router';
import { Button, Link, LinkButton } from '../../components/Button';
import { Icon } from '../../components/Icon';
import { ErrorNotice, StatusChip } from '../../components/Feedback';
import { CodeField, TextField } from '../../components/Field';
import { Screen, Title, TopBar, useDocumentTitle } from '../../components/Layout';
import { MessageButton } from '../../components/MessagePro';
import { useI18n } from '../../i18n';
import { isEmail } from '../../lib/email';
import { ltr } from '../../lib/bidi';
import { whatsAppUrl } from '../../lib/whatsapp';
import { sendFirstCode, useVerification } from './useVerification';

type Step = { name: 'email' } | { name: 'code'; email: string } | { name: 'list'; bookings: FoundBooking[] };

export function FindPage({ profile }: { profile: PublicProfile }): JSX.Element {
  const { t } = useI18n();
  const [step, setStep] = useState<Step>({ name: 'email' });
  useDocumentTitle(t('bk11.title'));
  const message = whatsAppUrl(profile.whatsappE164, t('wa.hello', { name: profile.firstName }));
  // The way to her once the search is done, in the one help slot (Layout.tsx, WCAG 3.2.6).
  const help = step.name === 'list' ? <MessageButton url={message} name={profile.firstName} variant="secondary" /> : undefined;
  return (
    <Screen top={<TopBar back={slugRoute(profile.slug)} backLabel={t('bk11.page', { name: profile.displayName })} />} help={help}>
      {step.name === 'email' ? <EmailStep slug={profile.slug} onSend={(email) => { setStep({ name: 'code', email }); }} /> : null}
      {step.name === 'code' ? <CodeStep profile={profile} email={step.email} onFound={(bookings) => { setStep({ name: 'list', bookings }); }} /> : null}
      {step.name === 'list' ? <ListStep profile={profile} bookings={step.bookings} /> : null}
    </Screen>
  );
}

function EmailStep({ slug, onSend }: { slug: string; onSend: (email: string) => void }): JSX.Element {
  const { t, locale } = useI18n();
  const [input, setInput] = useState('');
  const [error, setError] = useState<string | undefined>();
  // WEB-2: "Send code" sends it and stays busy until the code step opens with the answer.
  const [sending, setSending] = useState(false);
  const send = (): void => {
    if (sending) return;
    const email = input.trim();
    if (!isEmail(email)) {
      setError(t('bk5.err.email'));
      return;
    }
    setSending(true);
    void sendFirstCode({ email, slug, locale, purpose: 'find' }).then(() => {
      onSend(email);
    });
  };
  return (
    <>
      <div class="stack">
        <Title>{t('bk11.title')}</Title>
        <p class="lead">{t('bk11.sub')}</p>
      </div>
      <form class="stack" noValidate onSubmit={(event) => { event.preventDefault(); send(); }}>
        <TextField label={t('bk5.email')} value={input} onInput={(value) => { setInput(value); setError(undefined); }} type="email" inputMode="email" autoComplete="email" placeholder="you@example.com" error={error} testId="email" dir="ltr" />
        <p class="well well-icon">
          <Icon name="lock" />
          <span>{t('bk11.note')}</span>
        </p>
        <Button busy={sending} type="submit" testId="send-code">
          {t('bk11.send')}
        </Button>
      </form>
    </>
  );
}

function CodeStep({ profile, email, onFound }: { profile: PublicProfile; email: string; onFound: (bookings: FoundBooking[]) => void }): JSX.Element {
  const { t, locale } = useI18n();
  const format = useFormatter();
  const verification = useVerification({ email, slug: profile.slug, locale, purpose: 'find' });
  const [code, setCode] = useState('');
  const [busy, setBusy] = useState(false);
  const [failure, setFailure] = useState<unknown>(null);

  const find = async (): Promise<void> => {
    if (code.length !== 6) return;
    const proof = await verification.confirm(code);
    if (proof === null) return;
    setBusy(true);
    setFailure(null);
    try {
      onFound(await api.findBookings({ slug: profile.slug, email, verification: proof }));
    } catch (error) {
      setFailure(error);
      setBusy(false);
    }
  };

  const codeError =
    verification.error?.code === 'codeInvalid' ? t('bk6.err.invalid') : verification.error?.code === 'codeExpired' ? t('bk6.err.expired') : verification.error?.code === 'tooManyAttempts' ? t('bk6.err.attempts') : undefined;

  return (
    <>
      <div class="stack">
        <Title>{t('bk6.title')}</Title>
        <p class="lead" aria-live="polite">{t('bk11.codeSub', { email: ltr(email) })}</p>
      </div>
      <form class="stack" noValidate onSubmit={(event) => { event.preventDefault(); void find(); }}>
        <CodeField label={t('bk11.code')} value={code} onInput={setCode} error={codeError} />
        {verification.seconds > 0 ? (
          <p class="meta" role="timer">{t('bk6.resendIn', { time: ltr(format.countdown(verification.seconds)) })}</p>
        ) : (
          <Button variant="tertiary" inline busy={verification.status === 'sending'} onClick={verification.send} testId="resend">
            {t('bk6.resend')}
          </Button>
        )}
        {/* D125: one error at a time; the newest (the search) before the code's. */}
        <ErrorNotice error={failure ?? (verification.status === 'failed' && codeError === undefined ? verification.error : null)} />
        <Button busy={busy || verification.confirming} disabled={code.length !== 6} type="submit" testId="find">
          {t('bk11.find')}
        </Button>
      </form>
    </>
  );
}

function ListStep({ profile, bookings }: { profile: PublicProfile; bookings: FoundBooking[] }): JSX.Element {
  const { t } = useI18n();
  const format = useFormatter();
  return (
    <>
      <div class="stack">
        <Title>{bookings.length > 0 ? t('bk11.found') : t('bk11.noneTitle')}</Title>
        <p class="lead" data-testid="found-count">
          {bookings.length > 0 ? t('bk11.count', { count: bookings.length, name: profile.firstName }) : t('bk11.none')}
        </p>
      </div>
      <ul class="stack">
        {bookings.map((booking) => (
          <li key={booking.manageToken}>
            <Link to={manageRoute(booking.manageToken)} class="card list-row" testId="found-booking">
              <span class="grow">
                <span class="meta">{format.weekdayDate(booking.startsAt)}</span>
                <b class="moment tn">{format.time(booking.startsAt)}</b>
                <b class="strong">
                  <bdi>{booking.serviceName}</bdi>
                </b>
                <span class="sub">
                  {t('bk9.with', { name: profile.displayName, meta: format.minutes(Math.round((Date.parse(booking.endsAt) - Date.parse(booking.startsAt)) / 60_000)) })}
                </span>
                {/* WEB-19: a request still waiting says so here too, as on its own page. */}
                {booking.status === 'pendingApproval' ? (
                  <span data-testid="found-pending">
                    <StatusChip kind="pending">{t('bk9.status.pending')}</StatusChip>
                  </span>
                ) : null}
                <span class="strong rose">{t('bk11.open')}</span>
              </span>
              <Icon name="chevron" class="icon-quiet" />
            </Link>
          </li>
        ))}
      </ul>
      {bookings.length > 0 ? <p class="well well-icon"><Icon name="link" /><span>{t('bk11.keepLink')}</span></p> : null}
      {/* WEB-19: nothing found is a way to book, not a dead end. */}
      {bookings.length === 0 && profile.booking.acceptingBookings && profile.services.length > 0 ? (
        <LinkButton to={slugRoute(profile.slug, 'service')} testId="find-book">
          {t('bk1.book')}
        </LinkButton>
      ) : null}
      <p class="foot-note">{t('bk11.notExpected', { name: profile.firstName })}</p>
      <LinkBack profile={profile} />
    </>
  );
}

function LinkBack({ profile }: { profile: PublicProfile }): JSX.Element {
  const { t } = useI18n();
  return (
    <LinkButton to={slugRoute(profile.slug)} variant="tertiary" testId="back-to-page">
      {t('bk11.back', { name: profile.displayName })}
    </LinkButton>
  );
}
