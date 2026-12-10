// Form fields. Labels are real <label>s, errors are tied to their field with aria-describedby and announced, and
// the digits a person types in any script are normalized to ASCII as she types (docs/07 section 7).

import type { JSX } from 'preact';
import { useId } from 'preact/hooks';

import { toAsciiDigits } from '../lib/digits';
import { describedBy, FieldFrame } from './FieldFrame';
import { Icon } from './Icon';

interface TextFieldProps {
  readonly label: string;
  /** Keep the label for assistive technology only: the screen's heading already asks the question. */
  readonly labelHidden?: boolean;
  readonly value: string;
  readonly onInput: (value: string) => void;
  readonly type?: 'text' | 'email' | 'tel' | 'search';
  readonly inputMode?: 'text' | 'email' | 'tel' | 'numeric' | 'decimal';
  readonly autoComplete?: string;
  readonly placeholder?: string;
  readonly optional?: boolean;
  readonly error?: string | undefined;
  readonly hint?: string | undefined;
  readonly maxLength?: number;
  /** A clinical or personal field: no autofill, no spellcheck, no suggestions sent to third parties (docs/10 section 5). */
  readonly sensitive?: boolean;
  readonly testId?: string;
  readonly id?: string;
  readonly dir?: 'ltr' | 'rtl' | 'auto';
  /** When she leaves the field (a note that would flicker while she types waits for it). */
  readonly onBlur?: () => void;
}

export function TextField({ label, labelHidden = false, value, onInput, type = 'text', inputMode, autoComplete, placeholder, optional, error, hint, maxLength, sensitive = false, testId, id: given, dir, onBlur }: TextFieldProps): JSX.Element {
  const generated = useId();
  const id = given ?? generated;
  return (
    <FieldFrame id={id} label={label} labelHidden={labelHidden} optional={optional ?? false} error={error} hint={hint}>
      <input
        id={id}
        class="input"
        type={type}
        value={value}
        inputMode={inputMode}
        autoComplete={sensitive ? 'off' : autoComplete}
        autoCapitalize={sensitive ? 'off' : undefined}
        autoCorrect={sensitive ? 'off' : undefined}
        spellcheck={sensitive ? false : undefined}
        placeholder={placeholder}
        maxLength={maxLength}
        aria-invalid={error === undefined ? undefined : 'true'}
        aria-describedby={describedBy(id, error, hint)}
        data-testid={testId}
        dir={dir}
        onInput={(event) => {
          onInput(event.currentTarget.value);
        }}
        onBlur={onBlur}
      />
    </FieldFrame>
  );
}

interface SelectFieldProps<T extends string> {
  readonly label: string;
  readonly value: T | '';
  /** The first, empty choice of an optional field ("Prefer not to say"); without it a value is always chosen. */
  readonly emptyLabel?: string;
  readonly options: readonly { readonly value: T; readonly label: string }[];
  readonly onChange: (value: T | '') => void;
  readonly optional?: boolean;
  readonly hint?: string | undefined;
  readonly testId?: string;
}

/**
 * Four to seven fixed choices (D108/D109, the app's menu row): the browser's own picker, which on a phone is the system
 * wheel or list, with the chevron that says it opens.
 */
export function SelectField<T extends string>({ label, value, emptyLabel, options, onChange, optional, hint, testId }: SelectFieldProps<T>): JSX.Element {
  const id = useId();
  return (
    <FieldFrame id={id} label={label} optional={optional ?? false} hint={hint}>
      <span class="select-wrap">
        <select
          id={id}
          class="select"
          value={value}
          aria-describedby={describedBy(id, undefined, hint)}
          data-testid={testId}
          onChange={(event) => {
            onChange(event.currentTarget.value as T | '');
          }}
        >
          {emptyLabel === undefined ? null : <option value="">{emptyLabel}</option>}
          {options.map((option) => (
            <option key={option.value} value={option.value}>
              {option.label}
            </option>
          ))}
        </select>
        <Icon name="chevron" class="select-chevron" />
      </span>
    </FieldFrame>
  );
}

interface TextAreaProps {
  readonly label: string;
  readonly labelHidden?: boolean;
  readonly value: string;
  readonly onInput: (value: string) => void;
  readonly placeholder?: string;
  readonly optional?: boolean;
  readonly error?: string | undefined;
  readonly hint?: string | undefined;
  readonly maxLength?: number;
  readonly sensitive?: boolean;
  readonly testId?: string;
  readonly rows?: number;
}

export function TextArea({ label, labelHidden, value, onInput, placeholder, optional, error, hint, maxLength, sensitive = false, testId, rows = 4 }: TextAreaProps): JSX.Element {
  const id = useId();
  return (
    <FieldFrame id={id} label={label} labelHidden={labelHidden ?? false} optional={optional ?? false} error={error} hint={hint}>
      <textarea
        id={id}
        class="textarea"
        rows={rows}
        value={value}
        placeholder={placeholder}
        maxLength={maxLength}
        autoComplete={sensitive ? 'off' : undefined}
        autoCapitalize={sensitive ? 'off' : undefined}
        autoCorrect={sensitive ? 'off' : undefined}
        spellcheck={sensitive ? false : undefined}
        aria-invalid={error === undefined ? undefined : 'true'}
        aria-describedby={describedBy(id, error, hint)}
        data-testid={testId}
        onInput={(event) => {
          onInput(event.currentTarget.value);
        }}
      />
    </FieldFrame>
  );
}

interface CodeFieldProps {
  readonly label: string;
  readonly value: string;
  readonly onInput: (value: string) => void;
  readonly error?: string | undefined;
  readonly length?: number;
  readonly testId?: string;
}

/** A one-time code: numeric keyboard, autofill from the SMS, any digit system accepted and turned into ASCII. */
export function CodeField({ label, value, onInput, error, length = 6, testId = 'code' }: CodeFieldProps): JSX.Element {
  const id = useId();
  return (
    <FieldFrame id={id} label={label} error={error} hint={undefined}>
      <input
        id={id}
        class="input input-code"
        type="text"
        inputMode="numeric"
        autoComplete="one-time-code"
        maxLength={length * 2}
        value={value}
        aria-invalid={error === undefined ? undefined : 'true'}
        aria-describedby={describedBy(id, error, undefined)}
        data-testid={testId}
        onInput={(event) => {
          onInput(toAsciiDigits(event.currentTarget.value).replace(/\D/g, '').slice(0, length));
        }}
      />
    </FieldFrame>
  );
}

