// Buttons and links, on the same four levels as the app (D107, DESIGN.md "Buttons"; one pattern for both, D109):
// 1. primary, the brand action colour with the dark `on-action` label (white on the orange is under 4.5:1), at most one
//    visible per screen or sheet; 2. secondary, the app's solid level (surface, ink label, field border), and `hero` for
//    actions on the graphite hero; 3. tertiary (text only, full width) and `link` (text only, sized to its words);
// 4. destructive, a neutral button with the coral label for the first step, and `destructiveConfirm` (the deepened red
//    with a white label) only for the final confirmation. Destructive actions are never the visual primary.

import type { ComponentChildren, JSX } from 'preact';
import { useEffect, useState } from 'preact/hooks';

import { navigate, routePath, type Route } from '../app/router';
import { useT } from '../i18n';

export type ButtonVariant = 'primary' | 'secondary' | 'tertiary' | 'hero' | 'link' | 'destructive' | 'destructiveConfirm';

const VARIANT_CLASS: Record<ButtonVariant, string> = {
  primary: 'btn btn-primary',
  secondary: 'btn btn-secondary',
  tertiary: 'btn btn-tertiary',
  hero: 'btn btn-hero',
  // The compact text level (the app's `belloLink`): no button frame, the underlined rose link, 44 px tall where it stands alone.
  link: 'link-button',
  destructive: 'btn btn-destructive',
  destructiveConfirm: 'btn btn-destructive-confirm',
};

/** The class list of a level: the only way a screen gets a button look (no `btn` classes written by hand). */
export function buttonClass(variant: ButtonVariant, inline = false, extra?: string): string {
  return [VARIANT_CLASS[variant], inline && variant !== 'link' ? 'btn-inline' : '', extra ?? ''].filter(Boolean).join(' ');
}

const classes = buttonClass;

interface ButtonProps {
  readonly variant?: ButtonVariant;
  readonly inline?: boolean;
  /** The dimmed state keeps the button focusable and announced ("dimmed"); a press explains what is missing. */
  readonly disabled?: boolean;
  readonly busy?: boolean;
  readonly onClick?: (event: MouseEvent) => void;
  /** WEB-17: a press on the dimmed button, so the screen can say what is missing instead of doing nothing. */
  readonly onDisabledPress?: () => void;
  readonly children: ComponentChildren;
  readonly id?: string;
  readonly type?: 'button' | 'submit';
  readonly describedBy?: string;
  readonly testId?: string;
  readonly class?: string;
  /** A button that shows and hides a region (a disclosure): its state and the region it controls. */
  readonly expanded?: boolean;
  readonly controls?: string;
}

/** How long a wait goes unannounced: past it a screen reader hears the loading line (aria-busy alone is rarely read). */
export const BUSY_ANNOUNCE_MS = 1000;

/** True once `busy` has lasted BUSY_ANNOUNCE_MS; false again as soon as the wait ends. */
function useLongWait(busy: boolean): boolean {
  const [long, setLong] = useState(false);
  useEffect(() => {
    if (!busy) {
      setLong(false);
      return;
    }
    const timer = window.setTimeout(() => {
      setLong(true);
    }, BUSY_ANNOUNCE_MS);
    return () => {
      window.clearTimeout(timer);
    };
  }, [busy]);
  return busy && long;
}

/**
 * The one button. `busy` is the wait for the server (WEB-2 audit, 2026-11-29): the screen sets it in the tap itself,
 * before its first await, and keeps it until the next step shows or an error does. The button keeps its words, shows
 * the spinner, carries aria-busy and ignores taps; past a second a hidden status line says "Loading…".
 */
export function Button({ variant = 'primary', inline = false, disabled = false, busy = false, onClick, onDisabledPress, children, id, type = 'button', describedBy, testId, class: extra, expanded, controls }: ButtonProps): JSX.Element {
  const t = useT();
  const longWait = useLongWait(busy);
  return (
    <>
    <button
      type={type}
      id={id}
      class={classes(variant, inline, extra)}
      aria-disabled={disabled || busy ? 'true' : undefined}
      aria-busy={busy ? 'true' : undefined}
      aria-describedby={describedBy}
      aria-expanded={expanded === undefined ? undefined : expanded ? 'true' : 'false'}
      aria-controls={controls}
      data-testid={testId}
      onClick={(event) => {
        if (disabled || busy) {
          event.preventDefault();
          if (disabled && !busy) onDisabledPress?.();
          return;
        }
        onClick?.(event);
      }}
    >
      {busy ? <span class="spinner" aria-hidden="true" /> : null}
      {children}
    </button>
    {longWait ? (
      <span class="sr-only" role="status" data-testid={testId === undefined ? undefined : `${testId}-waiting`}>
        {t('common.loading')}
      </span>
    ) : null}
    </>
  );
}

function plainClick(event: MouseEvent): boolean {
  return event.button === 0 && !event.metaKey && !event.ctrlKey && !event.shiftKey && !event.altKey && !event.defaultPrevented;
}

interface LinkProps {
  readonly to: Route | string;
  readonly children: ComponentChildren;
  readonly class?: string;
  readonly replace?: boolean;
  readonly ariaLabel?: string;
  readonly testId?: string;
  readonly id?: string;
}

/** An internal link: a real `<a href>` (so it can be opened in a new tab and read by assistive tech) that routes in place. */
export function Link({ to, children, class: className, replace = false, ariaLabel, testId, id }: LinkProps): JSX.Element {
  const href = typeof to === 'string' ? to : routePath(to);
  return (
    <a
      id={id}
      href={href}
      class={className}
      aria-label={ariaLabel}
      data-testid={testId}
      onClick={(event) => {
        if (!plainClick(event)) return;
        event.preventDefault();
        navigate(to, replace);
      }}
    >
      {children}
    </a>
  );
}

interface LinkButtonProps extends Omit<LinkProps, 'class'> {
  readonly variant?: ButtonVariant;
  readonly inline?: boolean;
}

export function LinkButton({ variant = 'primary', inline = false, ...rest }: LinkButtonProps): JSX.Element {
  return <Link {...rest} class={classes(variant, inline)} />;
}

interface ExternalProps {
  readonly href: string;
  readonly children: ComponentChildren;
  readonly variant?: ButtonVariant;
  readonly class?: string;
  readonly testId?: string;
  readonly download?: string;
}

/** A link that leaves the page (WhatsApp, Google Calendar): new tab, no opener, no referrer. */
export function ExternalLink({ href, children, variant, class: className, testId, download }: ExternalProps): JSX.Element {
  return (
    <a href={href} target="_blank" rel="noopener noreferrer" class={variant === undefined ? className : classes(variant, false, className)} data-testid={testId} download={download}>
      {children}
    </a>
  );
}

interface IconButtonProps {
  readonly label: string;
  readonly onClick: () => void;
  readonly disabled?: boolean;
  readonly children: ComponentChildren;
  readonly testId?: string;
}

/** An icon-only control: always labelled, always at least 44 by 44. */
export function IconButton({ label, onClick, disabled = false, children, testId }: IconButtonProps): JSX.Element {
  return (
    <button
      type="button"
      class="icon-btn"
      aria-label={label}
      aria-disabled={disabled ? 'true' : undefined}
      data-testid={testId}
      onClick={() => {
        if (!disabled) onClick();
      }}
    >
      {children}
    </button>
  );
}
