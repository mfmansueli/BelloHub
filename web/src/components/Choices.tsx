// Choices built on native inputs (radio, checkbox), so the keyboard, focus and screen readers work without extra code.

import type { ComponentChildren, JSX } from 'preact';

import { Icon } from './Icon';

/** The card that holds the options of one question. Inside a question's own card it draws no second one. */
export function OptionList({ children }: { children: ComponentChildren }): JSX.Element {
  return <div class="options">{children}</div>;
}

interface OptionProps {
  readonly type: 'radio' | 'checkbox';
  readonly name: string;
  readonly value: string;
  readonly checked: boolean;
  readonly onChange: (checked: boolean) => void;
  /** A radio whose answer may be taken back: choosing the chosen one again clears it (a native radio cannot). */
  readonly onClear?: () => void;
  readonly title: ComponentChildren;
  readonly detail?: string;
  readonly price?: string | undefined;
  readonly testId?: string;
}

/** One row of a list with a check (D163): a radio or a checkbox that is a service, an add-on, an answer. */
export function Option({ type, name, value, checked, onChange, onClear, title, detail, price, testId }: OptionProps): JSX.Element {
  return (
    <label class="option">
      <input
        type={type}
        name={name}
        value={value}
        checked={checked}
        data-testid={testId}
        onClick={() => {
          // A radio becomes chosen before its click: chosen already here means she chose it again.
          if (checked && type === 'radio') onClear?.();
        }}
        onChange={(event) => {
          onChange(event.currentTarget.checked);
        }}
      />
      <span class="body">
        <b>{title}</b>
        {detail === undefined ? null : <span>{detail}</span>}
      </span>
      {price === undefined || price === '' ? null : <span class="price">{price}</span>}
      <span class="mark" aria-hidden="true">
        <Icon name="check" />
      </span>
    </label>
  );
}

interface ChipProps {
  readonly pressed: boolean;
  readonly onToggle: () => void;
  readonly children: ComponentChildren;
  readonly testId?: string;
  /** While its action is on its way (WEB-19): no second tap. */
  readonly disabled?: boolean;
  /** This chip's own action is on its way: the spinner and aria-busy, like the shared Button (WEB-2). */
  readonly busy?: boolean;
}

/** A toggle chip. `aria-pressed` carries the state; the fill is only the visual. */
export function Chip({ pressed, onToggle, children, testId, disabled = false, busy = false }: ChipProps): JSX.Element {
  // aria-disabled, not disabled: the chip keeps keyboard focus while its report is on its way.
  return (
    <button
      type="button"
      class="chip"
      aria-pressed={pressed ? 'true' : 'false'}
      aria-disabled={disabled || busy ? 'true' : undefined}
      aria-busy={busy ? 'true' : undefined}
      data-testid={testId}
      onClick={() => {
        if (!disabled && !busy) onToggle();
      }}
    >
      {busy ? <span class="spinner" aria-hidden="true" /> : null}
      {children}
    </button>
  );
}

interface SegmentedProps<T extends string> {
  readonly name: string;
  /** The group's name for screen readers; not shown (a visible heading or legend sits above it). */
  readonly legend: string;
  /** A visible heading that already names the group: it is used instead of the hidden legend, so it is read once. */
  readonly labelledBy?: string;
  /** A line that explains the choice (read after the group's name). */
  readonly describedBy?: string;
  readonly value: T | null;
  readonly options: readonly { readonly value: T; readonly label: string }[];
  readonly onChange: (value: T) => void;
  readonly testId?: string;
}

/**
 * Two or three exclusive choices (Yes / No, At the studio / At your home) as native radios in a fieldset: the browser
 * gives the radio role, the checked state, Tab into the chosen one and the arrow keys between them (mirrored in
 * right-to-left). `radiogroup` names the set as one choice. Each segment is at least 44 px tall and wraps onto a
 * second row rather than cutting a word (long languages, 200% text).
 */
export function Segmented<T extends string>({ name, legend, labelledBy, describedBy, value, options, onChange, testId }: SegmentedProps<T>): JSX.Element {
  return (
    <fieldset role="radiogroup" aria-labelledby={labelledBy} aria-describedby={describedBy}>
      {labelledBy === undefined ? <legend class="sr-only">{legend}</legend> : null}
      <div class="segmented">
        {options.map((option) => (
          <label key={option.value}>
            <input
              type="radio"
              name={name}
              value={option.value}
              checked={value === option.value}
              data-testid={testId === undefined ? undefined : `${testId}-${option.value}`}
              onChange={() => {
                onChange(option.value);
              }}
            />
            <span>{option.label}</span>
          </label>
        ))}
      </div>
    </fieldset>
  );
}
