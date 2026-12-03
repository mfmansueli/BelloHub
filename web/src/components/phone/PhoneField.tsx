// The phone field of every form (decision H): a compact country control with its calling code, and one number input
// that formats as she types. The text is never judged while she types; the form checks it when it is sent.

import type { JSX } from 'preact';
import { useId, useState } from 'preact/hooks';

import { useI18n } from '../../i18n';
import { ltr } from '../../lib/bidi';
import { callingCodeOfCountry, countryNames, toPhoneCountry } from '../../lib/phone/countries';
import type { PhoneEntry } from '../../lib/phone/entry';
import { asksAreaCode, unbroken } from '../../lib/phone/hint';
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
  // The text that kept its own country when she picked another one. The note about it goes away with the text.
  const [kept, setKept] = useState<string | null>(null);
  const start = toPhoneCountry(suggested);
  const { ref, engine, choose, handlers } = usePhoneInput({ entry: value, onChange, confirms: false, suggested: start });

  const { country } = value;
  const ownCode = callingCodeOfCountry(country);
  // A text with its own plus shows that code; the country is named only when the code is its.
  const end = value.text.length;
  const read = engine?.edit({ text: value.text, start: end, end, replacement: '', action: 'insert', country, chosen: value.chosen, suggested: start });
  // Without the engine a text with a plus has a code nobody read yet: not the one of the country beside it.
  const code = read === undefined ? (value.text.trim().startsWith('+') ? null : ownCode) : read.callingCode;
  const shownCode = code === null ? null : ltr(`+${code}`);
  const name = countryNames(locale);
  const buttonLabel =
    shownCode === null
      ? t('phone.country.none')
      : country !== null && code === ownCode
        ? t('phone.country.button', { country: name(country), code: shownCode })
        : t('phone.country.code', { code: shownCode });
  const example = country === null ? null : (engine?.example(country, 'mobile') ?? null);
  const keptNote = kept === value.text && shownCode !== null ? t('phone.country.ownCode', { code: shownCode }) : undefined;
  const hint = ((): string | undefined => {
    if (keptNote !== undefined) return keptNote;
    if (country === null || example === null || code !== ownCode) return undefined;
    return asksAreaCode(country)
      ? t('phone.hint.area', { country: name(country), example: ltr(unbroken(example)) })
      : t('phone.hint', { country: name(country), example: ltr(unbroken(example)) });
  })();

  return (
    <FieldFrame id={id} label={label} error={error} hint={hint}>
      <>
        <div class="input-phone" role="group" aria-label={label}>
          <button
            type="button"
            class="input phone-country"
            aria-label={buttonLabel}
            aria-haspopup="dialog"
            data-testid={`${testId}-country`}
            data-country={country ?? ''}
            onClick={(event) => {
              // Safari does not focus a tapped button, and the closed list gives focus back to what had it.
              event.currentTarget.focus();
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
        {/* Focus goes back to the country control, which the hint does not describe. */}
        <span class="sr-only" role="status">{keptNote}</span>
        <CountrySheet
          open={open}
          onClose={() => {
            setOpen(false);
          }}
          country={country}
          suggested={suggested}
          testId={`${testId}-countries`}
          onChoose={(chosen) => {
            const after = choose(chosen);
            setKept(after.country === chosen ? null : after.text);
            setOpen(false);
          }}
        />
      </>
    </FieldFrame>
  );
}
