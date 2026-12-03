// The phone field of every form (decision H): a compact country control with its calling code, and one number input
// that formats as she types. The text is never judged while she types; the form checks it when it is sent.

import type { JSX } from 'preact';
import { useEffect, useId, useRef, useState } from 'preact/hooks';

import { useI18n } from '../../i18n';
import { ltr } from '../../lib/bidi';
import { asksAreaCode } from '../../lib/phone/areaCode';
import { callingCodeOfCountry, countryNames } from '../../lib/phone/countries';
import type { PhoneEntry } from '../../lib/phone/entry';
import { describedBy, FieldFrame } from '../FieldFrame';
import { Icon } from '../Icon';
import { CountrySheet } from './CountrySheet';
import { usePhoneInput } from './usePhoneInput';

interface Props {
  readonly label: string;
  readonly value: PhoneEntry;
  readonly onChange: (value: PhoneEntry) => void;
  /** The professional's country: first in the list, and never forced. */
  readonly suggested: string | null;
  readonly error?: string | undefined;
  readonly testId?: string;
}

export function PhoneField({ label, value, onChange, suggested, error, testId = 'phone' }: Props): JSX.Element {
  const { t, locale } = useI18n();
  const id = useId();
  const [open, setOpen] = useState(false);
  const button = useRef<HTMLButtonElement>(null);
  const { ref, engine, choose, handlers } = usePhoneInput({ entry: value, onChange, confirms: false });

  // Safari does not focus a tapped button, so the closed sheet would give focus back to nothing.
  const wasOpen = useRef(false);
  useEffect(() => {
    if (wasOpen.current && !open) button.current?.focus();
    wasOpen.current = open;
  }, [open]);

  const { country } = value;
  const ownCode = callingCodeOfCountry(country);
  // A text with its own plus shows that code; the country is named only when the code is its.
  const end = value.text.length;
  const read = engine?.edit({ text: value.text, start: end, end, replacement: '', action: 'insert', country, chosen: value.chosen });
  const code = read === undefined ? ownCode : read.callingCode;
  const shownCode = code === null ? null : ltr(`+${code}`);
  const name = countryNames(locale);
  const buttonLabel =
    shownCode === null
      ? t('phone.country.none')
      : country !== null && code === ownCode
        ? t('phone.country.button', { country: name(country), code: shownCode })
        : t('phone.country.code', { code: shownCode });
  const example = country === null ? null : (engine?.example(country, 'mobile') ?? null);
  const hint = ((): string | undefined => {
    if (country === null || example === null || code !== ownCode) return undefined;
    return asksAreaCode(country)
      ? t('phone.hint.area', { country: name(country), example: ltr(example) })
      : t('phone.hint', { country: name(country), example: ltr(example) });
  })();

  return (
    <FieldFrame id={id} label={label} error={error} hint={hint}>
      <>
        <div class="input-phone" role="group" aria-label={label}>
          <button
            ref={button}
            type="button"
            class="input phone-country"
            aria-label={buttonLabel}
            aria-haspopup="dialog"
            data-testid={`${testId}-country`}
            data-country={country ?? ''}
            onClick={() => {
              setOpen(true);
            }}
          >
            <span class="ltr tn">{code === null ? '+' : `+${code}`}</span>
            <Icon name="chevron" class="phone-country-chevron" />
          </button>
          <input
            ref={ref}
            id={id}
            class="input tn"
            type="tel"
            inputMode="tel"
            autoComplete="tel"
            value={value.text}
            aria-invalid={error === undefined ? undefined : 'true'}
            aria-describedby={describedBy(id, error, hint)}
            data-testid={testId}
            dir="ltr"
            {...handlers}
          />
        </div>
        <CountrySheet
          open={open}
          onClose={() => {
            setOpen(false);
          }}
          country={country}
          suggested={suggested}
          testId={`${testId}-countries`}
          onChoose={(chosen) => {
            choose(chosen);
            setOpen(false);
          }}
        />
      </>
    </FieldFrame>
  );
}
