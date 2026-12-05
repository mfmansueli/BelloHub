// The waitlist (docs/10 section 3): when no time works, she leaves her name, phone and the days that suit her; the
// professional is told and offers a freed time herself. No code is asked: a waitlist entry books nothing.

import type { JSX } from 'preact';
import { useRef, useState } from 'preact/hooks';

import { api } from '../../api/client';
import type { PublicProfile } from '../../api/types';
import { Button } from '../../components/Button';
import { ErrorNotice, StatusLine } from '../../components/Feedback';
import { TextField } from '../../components/Field';
import { PhoneField } from '../../components/phone/PhoneField';
import { Sheet } from '../../components/Sheet';
import { useI18n } from '../../i18n';
import { addDays, zonedDateKey } from '../../lib/datetime';
import { focusFirstInvalid } from '../../lib/focusInvalid';
import { checkCurrentPhone } from '../../lib/phone/checkPhone';
import { toPhoneCountry } from '../../lib/phone/countries';
import { emptyPhone } from '../../lib/phone/entry';
import { phoneErrorText } from '../../lib/phone/errorText';

interface Props {
  readonly open: boolean;
  readonly onClose: () => void;
  readonly profile: PublicProfile;
  readonly serviceId: string | null;
}

export function WaitlistSheet({ open, onClose, profile, serviceId }: Props): JSX.Element {
  const { t, locale } = useI18n();
  const today = zonedDateKey(Date.now(), profile.timeZoneID);
  const horizon = addDays(today, profile.booking.maxDaysAhead);
  const [name, setName] = useState('');
  const [phone, setPhone] = useState(emptyPhone(toPhoneCountry(profile.regionCode)));
  const [from, setFrom] = useState(today);
  const [to, setTo] = useState(addDays(today, 14));
  // What is on the screen now, read again after the number was checked.
  const screen = useRef({ name, phone, from, to });
  screen.current = { name, phone, from, to };
  const [errors, setErrors] = useState<{ name?: string; phone?: string; days?: string }>({});
  const [busy, setBusy] = useState(false);
  const sending = useRef(false);
  const [failure, setFailure] = useState<unknown>(null);
  const [done, setDone] = useState(false);

  const join = async (): Promise<void> => {
    const next: { name?: string; phone?: string; days?: string } = {};
    const checked = await checkCurrentPhone(() => ({ entry: screen.current.phone, confirm: null }));
    const now = screen.current;
    if (now.name.trim().length < 2) next.name = t('bk5.err.name');
    if (!checked.ok) next.phone = phoneErrorText(t, locale, checked, now.phone.country);
    if (now.to < now.from) next.days = t('wait.err.days');
    setErrors(next);
    if (Object.keys(next).length > 0) focusFirstInvalid();
    if (Object.keys(next).length > 0 || !checked.ok || serviceId === null) return;
    setFailure(null);
    try {
      await api.joinWaitlist({ slug: profile.slug, serviceId, name: now.name.trim(), phone: checked.e164, locale, dayFrom: now.from, dayTo: now.to });
      setDone(true);
    } catch (error) {
      setFailure(error);
    }
  };

  const submit = (): void => {
    if (sending.current) return;
    sending.current = true;
    setBusy(true);
    void join().finally(() => {
      sending.current = false;
      setBusy(false);
    });
  };

  return (
    <Sheet open={open} onClose={() => { if (!busy) onClose(); }} title={done ? t('bk4.waitJoined') : t('wait.title')} testId="waitlist-sheet" closeButton={done}>
      {done ? (
        <StatusLine tone="success" icon="check" live="polite" testId="waitlist-done">
          {t('bk4.waitJoinedSub', { name: profile.firstName })}
        </StatusLine>
      ) : (
        <form
          class="stack mt-md"
          noValidate
          onSubmit={(event) => {
            event.preventDefault();
            submit();
          }}
        >
          <p class="lead">{t('wait.text', { name: profile.firstName })}</p>
          <TextField label={t('bk5.name')} value={name} onInput={setName} autoComplete="name" error={errors.name} testId="wait-name" />
          <PhoneField
            label={t('bk5.phone')}
            value={phone}
            onChange={setPhone}
            suggested={profile.regionCode}
            error={errors.phone}
            testId="wait-phone"
          />
          <div class="field">
            <label for="wait-from">{t('wait.from')}</label>
            <input id="wait-from" class="input" type="date" min={today} max={horizon} value={from} onInput={(e) => { setFrom(e.currentTarget.value); }} />
          </div>
          <div class="field">
            <label for="wait-to">{t('wait.to')}</label>
            <input id="wait-to" class="input" type="date" min={today} max={horizon} value={to} aria-invalid={errors.days === undefined ? undefined : 'true'} onInput={(e) => { setTo(e.currentTarget.value); }} />
            {errors.days === undefined ? null : <p class="field-error" role="alert">{errors.days}</p>}
          </div>
          <ErrorNotice error={failure} />
          <Button busy={busy} type="submit" testId="wait-submit">
            {t('wait.submit')}
          </Button>
          <Button variant="tertiary" disabled={busy} onClick={onClose}>
            {t('common.cancel')}
          </Button>
        </form>
      )}
    </Sheet>
  );
}
