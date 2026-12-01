// Bk-5: who is coming. Name, phone (the identity), e-mail (the page verifies it), and "Good to
// know" (the professional's rules, as published). No account and no password: a code confirms it is her next,
// unless this browser is a trusted device for this page and this address (API.md 5.8): then it goes straight on.

import type { JSX } from 'preact';
import { useEffect, useState } from 'preact/hooks';

import type { PublicProfile } from '../../api/types';
import { useFormatter } from '../../app/context';
import { navigate, slugRoute } from '../../app/router';
import { allowedStep, FLOW_STEPS, proofTarget } from '../../app/booking/machine';
import { useBooking } from '../../app/booking/store';
import { selectedAddOns, totals } from '../../app/booking/summary';
import { Button } from '../../components/Button';
import { Icon } from '../../components/Icon';
import { StatusLine } from '../../components/Feedback';
import { PhoneField, TextField } from '../../components/Field';
import { Screen, Title, TopBar, useDocumentTitle } from '../../components/Layout';
import { LegalDocumentView } from '../../components/Legal';
import { Sheet } from '../../components/Sheet';
import { useI18n } from '../../i18n';
import { isEmail } from '../../lib/email';
import { digitsOnly } from '../../lib/digits';
import { ltr } from '../../lib/bidi';
import { normalizePhone, phoneRegion } from '../../lib/phone';
import { trustedDeviceFor } from '../../lib/trustedDevice';
import { useRules } from '../../components/RuleList';
import { sendFirstCode } from './useVerification';

interface Errors {
  name?: string;
  phone?: string;
  confirmPhone?: string;
  email?: string;
  confirmEmail?: string;
}

export function YouStep({ profile }: { profile: PublicProfile }): JSX.Element | null {
  const { t, locale } = useI18n();
  const format = useFormatter();
  const [state, dispatch] = useBooking(profile.slug, profile.regionCode);
  const { draft } = state;
  const rules = useRules(profile.rules, profile);
  useDocumentTitle(t('bk5.title'));

  const redirect = allowedStep('you', state) !== 'you';
  useEffect(() => {
    if (redirect) navigate(slugRoute(profile.slug, 'time'), true);
  }, [redirect, profile.slug]);

  const [name, setName] = useState(draft.name);
  const [country, setCountry] = useState(draft.phoneCountry);
  const [phone, setPhone] = useState(draft.phoneInput);
  const [confirmPhone, setConfirmPhone] = useState(draft.phoneInput);
  const [email, setEmail] = useState(draft.email);
  const [confirmEmail, setConfirmEmail] = useState(draft.email);
  const [errors, setErrors] = useState<Errors>({});
  const [noticeOpen, setNoticeOpen] = useState(false);
  // From the tap until Bk-6 opens with the code's answer (WEB-2): the button stays busy and a second tap does nothing.
  const [sending, setSending] = useState(false);

  if (redirect || draft.startsAt === null) return null;

  const service = profile.services.find((candidate) => candidate.id === draft.serviceId);
  const summary = service === undefined ? null : totals(service, selectedAddOns(profile.addOns, draft.addOnIds), draft.guests);

  const submit = (): void => {
    if (sending) return;
    const next: Errors = {};
    if (name.trim().length < 2) next.name = t('bk5.err.name');
    if (!normalizePhone(phone, phoneRegion(country)).ok) next.phone = t('bk5.err.phone');
    const phoneDigits = digitsOnly(phone);
    const confirmDigits = digitsOnly(confirmPhone);
    if (!confirmDigits || phoneDigits !== confirmDigits) {
      next.confirmPhone = t('bk5.err.phoneMismatch');
    }
    if (!isEmail(email)) next.email = t('bk5.err.email');
    if (!confirmEmail.trim() || email.trim().toLowerCase() !== confirmEmail.trim().toLowerCase()) {
      next.confirmEmail = t('bk5.err.emailMismatch');
    }
    setErrors(next);
    if (Object.keys(next).length > 0) {
      // Focus the first field with a problem so the keyboard and a screen reader land on it.
      window.setTimeout(() => {
        document.querySelector<HTMLElement>('[aria-invalid="true"]')?.focus();
      }, 0);
      return;
    }
    const details = { name: name.trim(), phoneCountry: country, phoneInput: phone.trim(), email: email.trim() };
    dispatch({ type: 'setDetails', ...details });
    const device = trustedDeviceFor(profile.slug, details.email);
    if (device !== null) {
      // A returning client: the server decides whether the device may stand in for the code (it never does when the
      // booking would wait for her); if not, the page comes back to the code.
      dispatch({ type: 'verified', proof: { method: 'device', token: device }, target: proofTarget({ ...draft, ...details }) });
      navigate(slugRoute(profile.slug, 'firstVisit'));
      return;
    }
    // The code goes out from here, so the button that says "Send verification code" is the one that waits; Bk-6 then
    // opens with the answer (sent, or the error and its way out) instead of sending a second e-mail.
    setSending(true);
    void sendFirstCode({ email: details.email, slug: profile.slug, locale, purpose: 'booking', holdKey: draft.holdKey }).then(() => {
      navigate(slugRoute(profile.slug, 'verify'));
    });
  };

  return (
    <Screen
      top={<TopBar back={slugRoute(profile.slug, 'time')} step={{ current: 3, total: FLOW_STEPS }} />}
      bar={
        <Button busy={sending} onClick={submit} testId="send-code">
          {t('bk5.send')}
        </Button>
      }
    >
      <div>
        <Title>{t('bk5.title')}</Title>
        <p class="lead">{t('bk5.sub', { date: format.shortDate(draft.startsAt), time: ltr(format.time(draft.startsAt)), name: profile.firstName })}</p>
      </div>

      <form
        class="stack"
        noValidate
        onSubmit={(event) => {
          event.preventDefault();
          submit();
        }}
      >
        <TextField label={t('bk5.name')} value={name} onInput={setName} autoComplete="name" error={errors.name} testId="name" />
        <PhoneField label={t('bk5.phone')} countryLabel={t('bk5.phoneCountry')} country={country} input={phone} defaultCountry={profile.regionCode} error={errors.phone} onChange={(c, p) => { setCountry(c); setPhone(p); }} />
        <TextField
          label={t('bk5.confirmPhone')}
          type="tel"
          inputMode="tel"
          value={confirmPhone}
          error={errors.confirmPhone}
          testId="confirm-phone"
          dir="ltr"
          onInput={setConfirmPhone}
        />
        <TextField label={t('bk5.email')} value={email} onInput={setEmail} type="email" inputMode="email" autoComplete="email" placeholder="you@example.com" error={errors.email} testId="email" dir="ltr" />
        <TextField
          label={t('bk5.confirmEmail')}
          value={confirmEmail}
          onInput={setConfirmEmail}
          type="email"
          inputMode="email"
          autoComplete="email"
          placeholder="you@example.com"
          error={errors.confirmEmail}
          testId="confirm-email"
          dir="ltr"
        />
      </form>

      <p class="well well-icon">
        <Icon name="lock" />
        <span>{t('bk5.noAccount')}</span>
      </p>

      {draft.guests > 0 && summary !== null ? (
        <StatusLine icon="clock" testId="guest-total">
          {t('bk5.guestTotal', { total: format.minutes(summary.totalMinutes), name: profile.firstName })}
        </StatusLine>
      ) : null}

      {rules.lines.length === 0 ? null : (
        <section class="card" aria-labelledby="good-title">
          <h2 id="good-title" class="strong">
            {t('bk5.good')}
          </h2>
          <ul class="check-list mt-sm" lang={rules.lang}>
            {rules.lines.map((line, index) => (
              <li key={index}>
                <Icon name="check" />
                <span>{line.text}</span>
              </li>
            ))}
          </ul>
        </section>
      )}

      <p class="foot-note">
        {t('bk5.privacy', { name: profile.displayName })}{' '}
        <Button variant="link" onClick={() => { setNoticeOpen(true); }} testId="notice-open">
          {t('legal.noticeLink')}
        </Button>
      </p>
      <Sheet open={noticeOpen} onClose={() => { setNoticeOpen(false); }} title={t('legal.noticeLink')} testId="notice-sheet">
        <LegalDocumentView document="client-notice" professionalName={profile.displayName} />
      </Sheet>
    </Screen>
  );
}
