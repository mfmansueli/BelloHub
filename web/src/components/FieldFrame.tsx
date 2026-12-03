// The frame of every form field: a real <label>, the hint and the error tied to the field with aria-describedby.

import type { JSX } from 'preact';

import { useT } from '../i18n';
import { Icon } from './Icon';

interface FieldFrameProps {
  readonly id: string;
  readonly label: string;
  /** Keep the label for assistive technology but do not show it (the question around it already says it). */
  readonly labelHidden?: boolean;
  readonly optional?: boolean;
  readonly error?: string | undefined;
  readonly hint?: string | undefined;
  readonly children: JSX.Element;
}

export function FieldFrame({ id, label, labelHidden = false, optional = false, error, hint, children }: FieldFrameProps): JSX.Element {
  const t = useT();
  return (
    <div class="field">
      <label for={id} class={labelHidden ? 'sr-only' : undefined}>
        {label}
        {optional ? <span class="optional"> · {t('common.optional')}</span> : null}
      </label>
      {children}
      {hint === undefined ? null : (
        <p class="field-hint" id={`${id}-hint`}>
          {hint}
        </p>
      )}
      {error === undefined ? null : (
        <p class="field-error" id={`${id}-error`} role="alert">
          <Icon name="alert" />
          <span>{error}</span>
        </p>
      )}
    </div>
  );
}

export function describedBy(id: string, error: string | undefined, hint: string | undefined): string | undefined {
  const ids = [hint === undefined ? '' : `${id}-hint`, error === undefined ? '' : `${id}-error`].filter(Boolean);
  return ids.length === 0 ? undefined : ids.join(' ');
}
