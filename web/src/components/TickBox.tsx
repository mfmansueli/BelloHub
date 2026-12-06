// A box she ticks to agree (the authorization before sending photos and files, "I have read and agree" on a consent):
// a native checkbox, so the keyboard and screen readers work, drawn as a visible square that starts empty. Unlike an
// Option row (whose check shows only once chosen), an agreement must show the empty box: an unticked agreement is a
// state to see, not a missing mark.

import type { ComponentChildren, JSX } from 'preact';

import { Icon } from './Icon';

interface TickBoxProps {
  readonly checked: boolean;
  readonly onChange: (checked: boolean) => void;
  readonly children: ComponentChildren;
  /** The error under the box, when "Send" or "Sign" was pressed without it. */
  readonly error?: string | undefined;
  readonly testId?: string;
  readonly id?: string;
}

export function TickBox({ checked, onChange, children, error, testId, id }: TickBoxProps): JSX.Element {
  const errorId = id === undefined ? undefined : `${id}-error`;
  return (
    <div class="tick-field" data-invalid={error === undefined ? undefined : 'true'}>
      <label class="tick">
        <input
          type="checkbox"
          id={id}
          checked={checked}
          aria-invalid={error === undefined ? undefined : 'true'}
          aria-describedby={error === undefined ? undefined : errorId}
          data-testid={testId}
          onChange={(event) => {
            onChange(event.currentTarget.checked);
          }}
        />
        <span class="tick-box" aria-hidden="true">
          <Icon name="check" />
        </span>
        <span class="tick-text">{children}</span>
      </label>
      {error === undefined ? null : (
        <p class="field-error" id={errorId} role="alert">
          <Icon name="alert" />
          <span>{error}</span>
        </p>
      )}
    </div>
  );
}
