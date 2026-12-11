// A History API router in a screenful (docs/10 section 1: "no router library"). Paths are the contract of
// docs/10 section 2; Hosting rewrites every one of them to index.html.

import { createStore, useStore } from './store';

export type SlugStep =
  | 'home'
  | 'service'
  | 'professional'
  | 'time'
  | 'you'
  | 'verify'
  | 'firstVisit'
  | 'review'
  | 'booked'
  | 'find';

export type TokenStep = 'manage' | 'reschedule' | 'cancel' | 'form' | 'checkin' | 'data' | 'rebook';

/** D280 (BB11, BB12): the steps of her page preview; every step after the time ends it, since nothing is booked. */
export type PreviewStep = 'home' | 'service' | 'time' | 'end';

export type Route =
  | { readonly kind: 'landing' }
  | { readonly kind: 'privacy' }
  | { readonly kind: 'terms' }
  | { readonly kind: 'help' }
  | { readonly kind: 'accessibility' }
  | { readonly kind: 'impressum' }
  /** The license texts of the page's libraries, under the reserved word 'legal' so it takes no professional's address. */
  | { readonly kind: 'licenses' }
  | { readonly kind: 'notFound' }
  | { readonly kind: 'slug'; readonly slug: string; readonly step: SlugStep }
  | { readonly kind: 'manage'; readonly token: string; readonly step: TokenStep }
  | { readonly kind: 'portal'; readonly token: string; readonly step: 'home' | 'rebook' }
  /** FORMS-B: one form link per client and form version (`/f/{token}`), with no visit behind it. */
  | { readonly kind: 'formLink'; readonly token: string }
  /** D280: her draft page, opened from her app by a 30-minute preview token (`/v/{token}`); never bookable. */
  | { readonly kind: 'preview'; readonly token: string; readonly step: PreviewStep };

/** Words a professional can never claim as a slug, because they are routes or look official (docs/10 section 2). */
export const RESERVED_SLUGS: ReadonlySet<string> = new Set([
  'm', 'p', 'f', 'v', 'api', 'admin', 'app', 'www', 'privacy', 'terms', 'help', 'support', 'status', 'login', 'signin', 'signup',
  'assets', 'fonts', 'static', 'public', 'bello', 'bellohub', 'hub', 'mail', 'email', 'blog', 'docs', 'security', 'about',
  'contact', 'legal', 'cookies', 'sitemap', 'robots', 'favicon', 'index', 'manifest', 'well-known', 'accessibility',
  'impressum',
]);

/** Bello Hub's own pages (wave 5 AX-S): one word each, the App Store's privacy, terms and support URLs among them, and
 * the German and Austrian Impressum (/impressum, the address German visitors expect; D105). */
/** A Map, not an object literal, so a slug such as "constructor" never finds an inherited property. */
const INFO_PAGES: ReadonlyMap<string, 'privacy' | 'terms' | 'help' | 'accessibility' | 'impressum'> = new Map([
  ['privacy', 'privacy'],
  ['terms', 'terms'],
  ['help', 'help'],
  ['accessibility', 'accessibility'],
  ['impressum', 'impressum'],
] as const);

const SLUG = /^[a-z0-9](?:[a-z0-9-]{1,28})[a-z0-9]$/;
const TOKEN = /^[A-Za-z0-9_-]{16,64}$/;

const SLUG_PATHS: Readonly<Record<string, SlugStep>> = {
  service: 'service',
  professional: 'professional',
  time: 'time',
  you: 'you',
  verify: 'verify',
  'first-visit': 'firstVisit',
  review: 'review',
  booked: 'booked',
  find: 'find',
};

const PREVIEW_PATHS: Readonly<Record<string, PreviewStep>> = {
  service: 'service',
  time: 'time',
  end: 'end',
};

const TOKEN_PATHS: Readonly<Record<string, TokenStep>> = {
  reschedule: 'reschedule',
  cancel: 'cancel',
  form: 'form',
  checkin: 'checkin',
  data: 'data',
  rebook: 'rebook',
};

export function isValidSlug(value: string): boolean {
  return SLUG.test(value) && !RESERVED_SLUGS.has(value);
}

export function isValidToken(value: string): boolean {
  return TOKEN.test(value);
}

/**
 * The key of a waiting-list offer link (API.md 5.4), or null. SEC-22: the key rides in the fragment
 * (`/{slug}/time#offer=<holdKey>`), which never reaches a server log, a proxy or a mail scanner's request; the older
 * `?offer=` form is still read, so a link already sent keeps working.
 */
export function offerKeyOf(search: string, hash = ''): string | null {
  const key = new URLSearchParams(hash.replace(/^#/, '')).get('offer') ?? new URLSearchParams(search).get('offer');
  return key !== null && /^[A-Za-z0-9_-]{16,64}$/.test(key) ? key : null;
}

/**
 * SEC-22: an offer key that came in the query is moved to the fragment in the address bar (same entry, no reload), so
 * it is not copied on with the address or sent again with it. Returns the key, wherever it was.
 */
export function offerKeyFromLocation(): string | null {
  const { pathname, search, hash } = window.location;
  const key = offerKeyOf(search, hash);
  if (key === null || !new URLSearchParams(search).has('offer')) return key;
  const rest = new URLSearchParams(search);
  rest.delete('offer');
  const query = rest.toString();
  window.history.replaceState(window.history.state, '', `${pathname}${query === '' ? '' : `?${query}`}#offer=${key}`);
  return key;
}

export function parseRoute(pathname: string): Route {
  const segments = pathname.split('/').filter((part) => part !== '');
  const [first, second, third] = segments;
  if (first === undefined) return { kind: 'landing' };
  const info = INFO_PAGES.get(first);
  if (info !== undefined) return segments.length === 1 ? { kind: info } : { kind: 'notFound' };
  // The first store drafts linked /legal/terms and /legal/privacy; those addresses keep working ('legal' is reserved).
  if (first === 'legal') {
    if (second === 'licenses' && segments.length === 2) return { kind: 'licenses' };
    const page = second === 'terms' || second === 'privacy' ? second : undefined;
    return page !== undefined && segments.length === 2 ? { kind: page } : { kind: 'notFound' };
  }
  if (first === 'm') {
    if (second === undefined || !isValidToken(second)) return { kind: 'notFound' };
    if (third === undefined) return { kind: 'manage', token: second, step: 'manage' };
    const step = TOKEN_PATHS[third];
    return step === undefined || segments.length > 3 ? { kind: 'notFound' } : { kind: 'manage', token: second, step };
  }
  if (first === 'p') {
    if (second === undefined || !isValidToken(second)) return { kind: 'notFound' };
    if (third === undefined) return { kind: 'portal', token: second, step: 'home' };
    return third === 'rebook' && segments.length === 3 ? { kind: 'portal', token: second, step: 'rebook' } : { kind: 'notFound' };
  }
  if (first === 'v') {
    if (second === undefined || !isValidToken(second)) return { kind: 'notFound' };
    if (third === undefined) return { kind: 'preview', token: second, step: 'home' };
    const step = PREVIEW_PATHS[third];
    return step === undefined || segments.length > 3 ? { kind: 'notFound' } : { kind: 'preview', token: second, step };
  }
  if (first === 'f') {
    return second !== undefined && isValidToken(second) && segments.length === 2 ? { kind: 'formLink', token: second } : { kind: 'notFound' };
  }
  const slug = first.toLowerCase();
  if (!isValidSlug(slug)) return { kind: 'notFound' };
  if (second === undefined) return { kind: 'slug', slug, step: 'home' };
  const step = SLUG_PATHS[second];
  return step === undefined || segments.length > 2 ? { kind: 'notFound' } : { kind: 'slug', slug, step };
}

export function routePath(route: Route): string {
  switch (route.kind) {
    case 'landing':
      return '/';
    case 'privacy':
    case 'terms':
    case 'help':
    case 'accessibility':
    case 'impressum':
      return `/${route.kind}`;
    case 'licenses':
      return '/legal/licenses';
    case 'notFound':
      return '/';
    case 'slug': {
      if (route.step === 'home') return `/${route.slug}`;
      const word = Object.entries(SLUG_PATHS).find(([, step]) => step === route.step)?.[0] ?? '';
      return `/${route.slug}/${word}`;
    }
    case 'manage': {
      if (route.step === 'manage') return `/m/${route.token}`;
      const word = Object.entries(TOKEN_PATHS).find(([, step]) => step === route.step)?.[0] ?? '';
      return `/m/${route.token}/${word}`;
    }
    case 'portal':
      return route.step === 'home' ? `/p/${route.token}` : `/p/${route.token}/rebook`;
    case 'formLink':
      return `/f/${route.token}`;
    case 'preview':
      return route.step === 'home' ? `/v/${route.token}` : `/v/${route.token}/${route.step}`;
  }
}

/** Where a step of her booking flow leads inside a preview (D280): the client's steps after the time end it. */
const PREVIEW_STEP_OF: Readonly<Record<SlugStep, PreviewStep>> = {
  home: 'home',
  find: 'home',
  service: 'service',
  professional: 'service',
  time: 'time',
  you: 'end',
  verify: 'end',
  firstVisit: 'end',
  review: 'end',
  booked: 'end',
};

/**
 * A step of her booking page. Inside a preview (D280) the same screens lead to the preview's own steps, so nothing they
 * link to can reach her live page or book.
 */
export const slugRoute = (slug: string, step: SlugStep = 'home'): Route => {
  const token = previewToken();
  return token === null ? { kind: 'slug', slug, step } : { kind: 'preview', token, step: PREVIEW_STEP_OF[step] };
};
export const manageRoute = (token: string, step: TokenStep = 'manage'): Route => ({ kind: 'manage', token, step });

export const routeStore = createStore<Route>(
  typeof window === 'undefined' ? { kind: 'landing' } : parseRoute(window.location.pathname),
);

/** The preview token when a preview is on screen (D280), else null. Read from the address, so it is never stale. */
export function previewToken(): string | null {
  const route = routeStore.get();
  return route.kind === 'preview' ? route.token : null;
}

export function useRoute(): Route {
  return useStore(routeStore);
}

/**
 * Set when the person moved to another screen, so the next screen takes focus on its heading and a screen reader
 * announces it. It is not set for the first load, where the browser does the right thing.
 */
export const focusAfterNavigation = { pending: false };

/** True when the page keeps the person here and asks first; it calls `go` if she leaves anyway. */
type LeaveGuard = (go: () => void) => boolean;
let leaveGuard: LeaveGuard | null = null;

/** A page with unsent answers asks before one of its own links leaves it (app/formHistory.ts). Returns the release. */
export function guardLeaving(guard: LeaveGuard): () => void {
  leaveGuard = guard;
  return () => {
    if (leaveGuard === guard) leaveGuard = null;
  };
}

export function navigate(target: Route | string, replace = false): void {
  const path = typeof target === 'string' ? target : routePath(target);
  if (path === window.location.pathname) return;
  const go = (): void => {
    navigate(target, replace);
  };
  if (leaveGuard?.(go) === true) return;
  focusAfterNavigation.pending = true;
  if (replace) window.history.replaceState(null, '', path);
  else window.history.pushState(null, '', path);
  routeStore.set(parseRoute(path));
  window.scrollTo(0, 0);
}

export function startRouter(): () => void {
  const onPop = (): void => {
    focusAfterNavigation.pending = true;
    routeStore.set(parseRoute(window.location.pathname));
  };
  window.addEventListener('popstate', onPop);
  return () => {
    window.removeEventListener('popstate', onPop);
  };
}
