// Bk-5: who is coming. Name, phone (the identity), e-mail (the page verifies it), and "Good to
// know" (the professional's rules, as published). No account and no password: a code confirms it is her next,
// unless this browser is a trusted device for this page and this address (API.md 5.8): then it goes straight on.

import type { JSX } from 'preact';
import { useEffect, useRef, useState } from 'preact/hooks';

import type { PublicProfile } from '../../api/types';
import { useFormatter } from '../../app/context';
import { navigate, slugRoute } from '../../app/router';
import { allowedStep, FLOW_STEPS, proofTarget } from '../../app/booking/machine';
import { useBooking } from '../../app/booking/store';
import { selectedAddOns, totals } from '../../app/booking/summary';
import { Button } from '../../components/Button';
import { Icon } from '../../components/Icon';
import { StatusLine } from '../../components/Feedback';
import { TextField } from '../../components/Field';
import { Screen, Title, TopBar, useDocumentTitle } from '../../components/Layout';
import { LegalDocumentView } from '../../components/Legal';
import { PhoneConfirmField } from '../../components/phone/PhoneConfirmField';
import { PhoneField } from '../../components/phone/PhoneField';
import { Sheet } from '../../components/Sheet';
import { useI18n } from '../../i18n';
import { isEmail } from '../../lib/email';
import { ltr } from '../../lib/bidi';
import { focusFirstInvalid } from '../../lib/focusInvalid';
import { checkCurrentPhone, type PhoneRefused } from '../../lib/phone/checkPhone';
import { toPhoneCountry } from '../../lib/phone/countries';
import { keptPhone, type PhoneEntry } from '../../lib/phone/entry';
import { phoneErrorText } from '../../lib/phone/errorText';
import { trustedDeviceFor } from '../../lib/trustedDevice';
import { useRules } from '../../components/RuleList';
import { sendFirstCode } from './useVerification';

interface Details {
  readonly name: string;
  readonly phoneCountry: string | null;
  readonly phoneInput: string;
  readonly phoneE164: string;
  readonly email: string;
}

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
  // With a checked number the country came with it: a typed code does not replace it.
  const [phone, setPhone] = useState<PhoneEntry>(() =>
    keptPhone({ text: draft.phoneInput, country: draft.phoneCountry, chosen: draft.phoneE164 !== null }, toPhoneCountry(profile.regionCode)),
  );
  // Only a number that was confirmed before is not asked for twice again.
  const [confirmPhone, setConfirmPhone] = useState(draft.phoneE164 === null ? '' : draft.phoneInput);
  const [email, setEmail] = useState(draft.email);
  const [confirmEmail, setConfirmEmail] = useState(draft.email);
  const [errors, setErrors] = useState<Errors>({});
  const [noticeOpen, setNoticeOpen] = useState(false);
  // From the tap until Bk-6 opens with the code's answer (WEB-2): the button stays busy and a second tap does nothing.
  const [sending, setSending] = useState(false);
  const busy = useRef(false);
  // What is on the screen now, read again after the number was checked.
  const screen = useRef({ phone, confirmPhone, name, email, confirmEmail });
  screen.current = { phone, confirmPhone, name, email, confirmEmail };

  const editPhone = (next: PhoneEntry): void => {
    setPhone(next);
    // Only a draft that already holds a phone: there is no checked number before the first send.
    if (draft.phoneInput !== '') dispatch({ type: 'editPhone', phoneCountry: next.country, phoneInput: next.text.trim() });
  };

  const phoneErrors = (refused: PhoneRefused): Errors => {
    const text = phoneErrorText(t, locale, refused, screen.current.phone.country);
    return refused.field === 'phone' ? { phone: text } : { confirmPhone: text };
  };

  // A draft whose number was never checked (an older one, or a country that is not offered any more) opens with what is
  // wrong, instead of a screen that silently sends her back.
  useEffect(() => {
    if (draft.phoneE164 !== null || draft.phoneInput.trim() === '') return;
    const opened = screen.current.phone;
    const digits = (entry: PhoneEntry): string => entry.text.replace(/\D/g, '');
    void checkCurrentPhone(() => ({ entry: opened, confirm: null })).then((check) => {
      // Never about a text she is already writing. The engine may have grouped it meanwhile.
      if (!check.ok && digits(opened) === digits(screen.current.phone)) setErrors((shown) => ({ ...shown, ...phoneErrors(check) }));
    });
  }, []);

  if (redirect || draft.startsAt === null) return null;

  const service = profile.services.find((candidate) => candidate.id === draft.serviceId);
  const summary = service === undefined ? null : totals(service, selectedAddOns(profile.addOns, draft.addOnIds), draft.guests);

  /** The details when everything on the screen is right; null after showing what is not. */
  const check = async (): Promise<Details | null> => {
    const checked = await checkCurrentPhone(() => ({ entry: screen.current.phone, confirm: screen.current.confirmPhone }));
    // Read after the wait: what is on the screen now is what is judged and sent.
    const now = screen.current;
    const next: Errors = {};
    if (now.name.trim().length < 2) next.name = t('bk5.err.name');
    if (!isEmail(now.email)) next.email = t('bk5.err.email');
    if (!now.confirmEmail.trim() || now.email.trim().toLowerCase() !== now.confirmEmail.trim().toLowerCase()) {
      next.confirmEmail = t('bk5.err.emailMismatch');
    }
    if (!checked.ok) Object.assign(next, phoneErrors(checked));
    setErrors(next);
    if (!checked.ok || Object.keys(next).length > 0) {
      focusFirstInvalid();
      return null;
    }
    const { text, country } = now.phone;
    return { name: now.name.trim(), phoneCountry: country, phoneInput: text.trim(), phoneE164: checked.e164, email: now.email.trim() };
  };

  const send = async (): Promise<void> => {
    const details = await check();
    if (details === null) return;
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
    await sendFirstCode({ email: details.email, slug: profile.slug, locale, purpose: 'booking', holdKey: draft.holdKey });
    navigate(slugRoute(profile.slug, 'verify'));
  };

  const submit = (): void => {
    if (busy.current) return;
    busy.current = true;
    setSending(true);
    void send().finally(() => {
      busy.current = false;
      setSending(false);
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
        <PhoneField label={t('bk5.phone')} value={phone} onChange={editPhone} suggested={profile.regionCode} error={errors.phone} />
        <PhoneConfirmField label={t('bk5.confirmPhone')} value={confirmPhone} onChange={setConfirmPhone} country={phone.country} error={errors.confirmPhone} testId="confirm-phone" />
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
