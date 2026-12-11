// Notices, status chips, the success seal, loading skeletons and full-page states (empty, error, expired).
//
// Notices come in levels (D125, docs/plans/notice-levels.md), the same as in the app. Level 1, `StatusLine`: an icon
// and a line in the secondary ink, no box, for what only informs (a confirmation, an explanation, how long a time is
// held). Level 3, `Notice`: a tinted card, only for what blocks or is risky (the page not taking bookings, a time just
// taken, an error that stops a send, a safety line). Level 2, the app's action line, has no call site on this site: a
// client page never asks for an action that is not urgent. One notice per place (`pickNotice`, lib/noticeLevels.ts).

import type { ComponentChildren, JSX } from 'preact';

import { useT } from '../i18n';
import { ApiError } from '../api/errors';
import type { ApiErrorCode } from '../api/types';
import { Button } from './Button';
import { CheckMark, Icon, type IconName } from './Icon';
import { Screen, Title, useDocumentTitle } from './Layout';

/** A level 3 card: amber for what blocks or went wrong, coral for safety. */
export type NoticeKind = 'warning' | 'safety';

interface NoticeProps {
  readonly kind?: NoticeKind;
  readonly icon?: IconName;
  readonly title?: string;
  readonly children?: ComponentChildren;
  /** Errors and countdowns announce themselves politely; a message that must interrupt uses `alert`. */
  readonly live?: 'polite' | 'assertive';
  readonly testId?: string;
  /** For a control that points at this text (`aria-describedby`). */
  readonly id?: string;
}

export function Notice({ kind = 'warning', icon, title, children, live, testId, id }: NoticeProps): JSX.Element {
  return (
    <div id={id} class={`notice notice-${kind}`} role={live === 'assertive' ? 'alert' : live === 'polite' ? 'status' : undefined} data-testid={testId}>
      {icon === undefined ? null : <Icon name={icon} />}
      <div class="grow">
        {title === undefined ? null : <span class="strong">{title}</span>}
        {children}
      </div>
    </div>
  );
}

/** A level 1 line: the icon carries the tone (sage done, amber waiting or late); the words keep the secondary ink. */
export type StatusTone = 'neutral' | 'success' | 'warning';

interface StatusLineProps {
  readonly tone?: StatusTone;
  readonly icon?: IconName;
  readonly title?: string;
  readonly children?: ComponentChildren;
  readonly live?: 'polite';
  readonly testId?: string;
  readonly id?: string;
}

export function StatusLine({ tone = 'neutral', icon, title, children, live, testId, id }: StatusLineProps): JSX.Element {
  return (
    <div id={id} class={`status-line status-line-${tone}`} role={live === 'polite' ? 'status' : undefined} data-testid={testId}>
      {icon === undefined ? null : <Icon name={icon} />}
      <div class="grow">
        {title === undefined ? null : <span class="strong">{title}</span>}
        {children}
      </div>
    </div>
  );
}

export type StatusKind = 'confirmed' | 'pending' | 'next' | 'done' | 'attention';

export function StatusChip({ kind, children }: { kind: StatusKind; children: ComponentChildren }): JSX.Element {
  return <span class={`status status-${kind}`}>{children}</span>;
}

export function Seal({ tone = 'sage' }: { tone?: 'sage' | 'rose' | 'amber' }): JSX.Element {
  return (
    <span class={`seal${tone === 'sage' ? '' : ` seal-${tone}`}`} aria-hidden="true">
      <CheckMark />
    </span>
  );
}

export function SkeletonScreen(): JSX.Element {
  return (
    <Screen rise={false}>
      <div class="stack-lg" aria-busy="true">
        <div class="skeleton w-40 h-28" />
        <div class="skeleton skeleton-block" />
        <div class="skeleton skeleton-block" />
        <div class="skeleton skeleton-block" />
      </div>
    </Screen>
  );
}

interface FullStateProps {
  readonly title: string;
  readonly text?: string;
  readonly action?: { readonly label: string; readonly onClick: () => void };
  readonly children?: ComponentChildren;
  readonly testId?: string;
}

/** A friendly page for what cannot be shown: an expired link, a missing page, a failed load. */
export function FullState({ title, text, action, children, testId }: FullStateProps): JSX.Element {
  useDocumentTitle(title);
  return (
    <Screen>
      <div class="state" data-testid={testId}>
        <Title>{title}</Title>
        {text === undefined ? null : <p class="lead">{text}</p>}
        {action === undefined ? null : (
          <Button variant="secondary" inline onClick={action.onClick}>
            {action.label}
          </Button>
        )}
        {children}
      </div>
    </Screen>
  );
}

const ERROR_KEYS: Readonly<Record<ApiErrorCode, string>> = {
  invalidInput: 'err.invalidInput',
  notFound: 'err.generic',
  expired: 'err.generic',
  cancelled: 'err.generic',
  rateLimited: 'err.rateLimited',
  appCheck: 'err.appCheck',
  slotTaken: 'err.slotTaken',
  paused: 'err.generic',
  codeInvalid: 'err.generic',
  codeExpired: 'err.generic',
  verificationRequired: 'err.generic',
  tooManyAttempts: 'err.rateLimited',
  notAllowed: 'err.notAllowed',
  tooLarge: 'err.tooLarge',
  keyMismatch: 'err.generic',
  alreadyAnswered: 'err.generic',
  unavailable: 'err.unavailable',
  network: 'err.network',
  timeout: 'err.timeout',
  server: 'err.generic',
};

/** The sentence for an error: what happened and how to fix it, with no code and no detail. */
export function useErrorText(): (error: unknown) => string {
  const t = useT();
  return (error) => t(ERROR_KEYS[error instanceof ApiError ? error.code : 'network']);
}

/** A level 3 card. `title` says what did not happen when the page has more to say than the error sentence. */
export function ErrorNotice({ error, title, testId = 'error' }: { error: unknown; title?: string; testId?: string }): JSX.Element | null {
  const text = useErrorText();
  if (error === null || error === undefined) return null;
  return (
    <Notice kind="warning" icon="alert" live="assertive" title={title} testId={testId}>
      {text(error)}
    </Notice>
  );
}
