// The frame every screen shares: the top bar, the one centred column, the sticky action bar and the brand line.

import type { ComponentChildren, JSX, RefObject } from 'preact';
import { useEffect, useLayoutEffect, useRef } from 'preact/hooks';

import type { ProfessionalLite } from '../api/types';
import { useI18n, usePart, useT } from '../i18n';
import { hasLegal } from '../legal';
import { BrandMark, Icon } from './Icon';
import { Link } from './Button';
import { Mist } from './Mist';
import { avatarPair } from '../lib/avatarPair';
import { focusAfterNavigation, useRoute, type Route } from '../app/router';

export function initialsOf(name: string): string {
  const words = name.trim().split(/\s+/).filter(Boolean);
  const letters = words.length >= 2 ? [words[0], words[1]] : [words[0]];
  return letters.map((word) => Array.from(word ?? '')[0] ?? '').join('').toLocaleUpperCase();
}

/** Only a small `data:image/` URI is accepted: the CSP allows images from the page and from `data:` and nothing else. */
export function safePhoto(photo: string | undefined): string | undefined {
  return photo !== undefined && /^data:image\/(png|jpeg|webp|gif);base64,[A-Za-z0-9+/=]+$/.test(photo) && photo.length < 200_000 ? photo : undefined;
}

interface AvatarProps {
  readonly name: string;
  /** What never changes about the person (her page's slug): it chooses the colors behind the initials. */
  readonly id: string;
  readonly photo?: string | undefined;
  readonly size?: 'sm' | 'md' | 'lg';
}

export function Avatar({ name, id, photo, size = 'md' }: AvatarProps): JSX.Element {
  const safe = safePhoto(photo);
  const sized = size === 'lg' ? ' avatar-lg' : size === 'sm' ? ' avatar-sm' : '';
  return (
    <span class={`avatar avatar-${avatarPair(id)}${sized}`} aria-hidden="true">
      {safe === undefined ? initialsOf(name) : <img src={safe} alt="" width="96" height="96" />}
    </span>
  );
}

/** The professional's name beside her avatar, at the top of the token pages. */
export function ProHeader({ professional }: { professional: ProfessionalLite }): JSX.Element {
  return (
    <div class="brand-head">
      <Avatar name={professional.displayName} id={professional.slug} photo={professional.photo} />
      <bdi>{professional.displayName}</bdi>
    </div>
  );
}

interface TopBarProps {
  /** Where "back" goes. */
  readonly back: Route | string | null;
  readonly backLabel?: string;
  /** The current step and the number of steps, for the progress bar. */
  readonly step?: { readonly current: number; readonly total: number };
  readonly children?: ComponentChildren;
}

export function TopBar({ back, backLabel, step, children }: TopBarProps): JSX.Element {
  const t = useT();
  return (
    <header class="topbar">
      {back !== null ? (
        <Link to={back} class={backLabel === undefined ? 'back' : 'back back-text'} ariaLabel={backLabel === undefined ? t('common.back') : undefined} testId="back">
          <Icon name="back" />
          {backLabel}
        </Link>
      ) : null}
      {step !== undefined ? (
        <div class="progress" role="img" aria-label={t('common.step', { current: step.current, total: step.total })}>
          {Array.from({ length: step.total }, (_, index) => (
            <i key={index} class={index < step.current ? 'on' : ''} />
          ))}
        </div>
      ) : null}
      {children}
    </header>
  );
}

interface ScreenProps {
  readonly top?: ComponentChildren;
  readonly bar?: ComponentChildren;
  /**
   * The bar's action cannot be done yet (no time chosen): the bar stays at the end of the page instead of lying over
   * it, so it never hides the choices it waits for. It sticks once there is something to confirm.
   */
  readonly barWaits?: boolean;
  readonly children: ComponentChildren;
  /**
   * The one help slot (WCAG 3.2.6 Consistent Help): the way to reach the professional when it is not the page's own
   * action (`MessagePro`, the "Questions?" row, or the calm line when she has no number). Always the end of the main
   * area, after the page's content and before the brand line, on every page that has it.
   */
  readonly help?: ComponentChildren;
  /** The brand line at the very end; pages with a help slot pass it here so it stays after the slot. */
  readonly footer?: boolean;
  /** The page stands on the mist (D164): the first page and the pages that end something, no other. */
  readonly mist?: boolean;
  /** Stagger the blocks in (docs/09 section 3.1). */
  readonly rise?: boolean;
}

/**
 * WCAG 2.4.11 (Focus Not Obscured): keeps `--bar-block-size` on the root at the sticky bar's height, so the root's
 * `scroll-padding-block-end` (base.css) scrolls a focused field clear of the bar. Set through the CSSOM, which the
 * page's `style-src 'self'` allows (only style attributes in markup are refused). A layout effect, so the padding is in
 * place in the same frame as the bar: as a plain effect it came after paint, and a Tab pressed right after the page
 * showed (focus-obscured.spec.ts, under load) scrolled a health answer under the bar with no padding yet.
 */
function useBarSize(barRef: RefObject<HTMLDivElement>, present: boolean): void {
  useLayoutEffect(() => {
    const root = document.documentElement;
    const bar = barRef.current;
    if (!present || bar === null || typeof ResizeObserver === 'undefined') {
      root.style.removeProperty('--bar-block-size');
      return;
    }
    const update = (): void => {
      root.style.setProperty('--bar-block-size', `${Math.ceil(bar.getBoundingClientRect().height)}px`);
    };
    update();
    const observer = new ResizeObserver(update);
    observer.observe(bar);
    return () => {
      observer.disconnect();
      root.style.removeProperty('--bar-block-size');
    };
  }, [barRef, present]);
}

export function Screen({ top, bar, barWaits = false, children, help, footer = false, mist = false, rise = true }: ScreenProps): JSX.Element {
  const t = useT();
  const barRef = useRef<HTMLDivElement>(null);
  const hasBar = bar !== undefined && bar !== null;
  useBarSize(barRef, hasBar && !barWaits);
  // A new step announces itself: focus goes to its heading. In a layout effect, so it lands in the same task as the
  // render and never after she (or an autofill) is already in a field: as a plain effect it ran after paint, which on
  // a slow or busy device could be after the first keystroke, moving focus out of the field and losing what she typed
  // (seen as the rare WebKit timeout on the code step, w3-webcal.md:82 and w4-web.md:87). A field that already has
  // focus keeps it.
  useLayoutEffect(() => {
    if (!focusAfterNavigation.pending) return;
    focusAfterNavigation.pending = false;
    const active = document.activeElement;
    if (active instanceof HTMLElement && active !== document.body && document.getElementById('main')?.contains(active) === true) return;
    (document.getElementById('page-title') ?? document.getElementById('main'))?.focus({ preventScroll: true });
  }, []);
  return (
    <div class={`page route${mist ? ' on-mist' : ''}`}>
      {mist ? <Mist /> : null}
      {top}
      <main id="main" class={`content${rise ? ' rise' : ''}`} tabIndex={-1}>
        <PreviewBanner />
        {children}
        {help === undefined || help === null || help === false ? null : (
          <div class="help-slot" data-testid="help-slot">
            {help}
          </div>
        )}
        {footer ? <Footer /> : null}
      </main>
      {hasBar ? (
        // A named region, so the action bar is a landmark like the header and the main area (axe "region").
        <div ref={barRef} class={`bar bar-rise${barWaits ? ' bar-waiting' : ''}`} role="region" aria-label={t('common.actions')}>
          {bar}
        </div>
      ) : null}
    </div>
  );
}

export function Title({ children, id = 'page-title' }: { children: ComponentChildren; id?: string }): JSX.Element {
  return (
    <h1 id={id} class="title" tabIndex={-1}>
      {children}
    </h1>
  );
}

/** Keeps the browser tab title in step with the screen, so history and tabs make sense. */
export function useDocumentTitle(title: string | null): void {
  useEffect(() => {
    if (title !== null && title !== '') document.title = `${title} · Bello Hub`;
  }, [title]);
}

/** The brand line, then the accessibility statement (EAA: every client page reaches it, wave 5 AX-S, D95), then the
 * Impressum where the page's language has one (German: DDG § 5 asks that it be reachable from every page, D105). */
/**
 * D280 (BB11): on every screen of her page preview, first in the main area, the line that says it is a preview and that
 * nothing is booked from it (the notice's markup, which lives in Feedback.tsx, a module that needs this one).
 */
function PreviewBanner(): JSX.Element | null {
  return useRoute().kind === 'preview' ? <PreviewBannerLine /> : null;
}

/** Its words are a part of the catalog (`preview`) that only a preview loads. */
function PreviewBannerLine(): JSX.Element | null {
  const t = usePart('preview');
  if (t === null) return null;
  return (
    <div class="notice notice-warning" data-testid="preview-banner">
      <Icon name="info" />
      <div class="grow">{t('pv.banner')}</div>
    </div>
  );
}

export function Footer(): JSX.Element {
  const t = useT();
  const { locale } = useI18n();
  return (
    // One brand line, so the help slot stays the last thing before it (3.2.6, help-slot.spec.ts); it wraps when narrow.
    <div class="by">
      <BrandMark />
      <span>{t('common.by')}</span>
      <span aria-hidden="true">·</span>
      <Link to={{ kind: 'accessibility' }} class="by-link" testId="footer-accessibility">
        {t('info.link.accessibility')}
      </Link>
      {hasLegal('impressum', locale) ? (
        <>
          <span aria-hidden="true">·</span>
          <Link to={{ kind: 'impressum' }} class="by-link" testId="footer-impressum">
            {t('info.link.impressum')}
          </Link>
        </>
      ) : null}
    </div>
  );
}
