// The second phone field: it has no country control of its own (decision H). It reads with the first field's country,
// unless its text gives a country itself, and it is never filled from the first one while she types.

import type { JSX } from 'preact';
import { useId } from 'preact/hooks';

import { describedBy, FieldFrame } from '../FieldFrame';
import { usePhoneInput } from './usePhoneInput';

interface Props {
  readonly label: string;
  readonly value: string;
  readonly onChange: (text: string) => void;
  /** The country of the first field. */
  readonly country: string | null;
  readonly optional?: boolean;
  readonly error?: string | undefined;
  readonly testId: string;
}

export function PhoneConfirmField({ label, value, onChange, country, optional = false, error, testId }: Props): JSX.Element {
  const id = useId();
  const { ref, handlers } = usePhoneInput({
    entry: { text: value, country, chosen: true },
    onChange: (entry) => {
      onChange(entry.text);
    },
    confirms: true,
    suggested: null,
  });
  return (
    <FieldFrame id={id} label={label} optional={optional} error={error} hint={undefined}>
      <input
        ref={ref}
        id={id}
        class="input tn"
        type="tel"
        inputMode="tel"
        value={value}
        aria-invalid={error === undefined ? undefined : 'true'}
        aria-describedby={describedBy(id, error, undefined)}
        data-testid={testId}
        dir="ltr"
        {...handlers}
      />
    </FieldFrame>
  );
}
