// F3 and D224: what the page can tell about the device it runs on, from the browser's own signals only, so the consent
// page says the right thing for it. Two guesses, both only ever a hint:
//  - whether this looks like a computer (a fine pointer and no touch), so the page offers to move to a phone for the
//    finger signature and the selfie (D191);
//  - which browser it is (its user agent), so the help for a blocked camera names the steps of that
//    browser (W7e-1 to W7e-4). When the page does not recognise it, it says one generic line, never steps that could be
//    wrong. The page never assumes an iPhone or Safari: Android, other browsers and computers each get their own words.

export interface PointerSignals {
  readonly finePointer: boolean;
  readonly touchPoints: number;
}

export function looksLikeComputer(signals: PointerSignals): boolean {
  return signals.finePointer && signals.touchPoints === 0;
}

export function pointerSignals(): PointerSignals {
  if (typeof window === 'undefined') return { finePointer: false, touchPoints: 1 };
  return {
    finePointer: typeof window.matchMedia === 'function' && window.matchMedia('(pointer: fine)').matches && !window.matchMedia('(any-pointer: coarse)').matches,
    touchPoints: typeof navigator === 'undefined' ? 0 : navigator.maxTouchPoints,
  };
}

// MARK: - Which browser (W7e)

/** What the browser reports about itself (the user agent, and how many touch points its screen has). */
export interface BrowserSignals {
  readonly userAgent: string;
  readonly touchPoints: number;
}

/**
 * The browsers the camera help has steps for:
 *  - `iosSafari`: Safari on an iPhone or iPad (aA › Website Settings › Camera);
 *  - `iosApp`: another browser or app on an iPhone or iPad that names itself (the camera switch is in the iPhone's
 *    Settings, under that app's name);
 *  - `android`: Chrome or Samsung Internet on Android (the icon beside the address › Permissions › Camera);
 *  - `unknown`: anything else (an app's web view that does not say its name, another Android browser, a computer):
 *    one generic line, no steps.
 */
export type BrowserHelp =
  | { readonly kind: 'iosSafari' }
  | { readonly kind: 'iosApp'; readonly app: string }
  | { readonly kind: 'android' }
  | { readonly kind: 'unknown' };

/** The iOS apps that name themselves in the user agent, by the token they add, with the name their Settings row shows. */
const IOS_APPS: readonly (readonly [RegExp, string])[] = [
  [/CriOS\//, 'Chrome'],
  [/FxiOS\//, 'Firefox'],
  [/EdgiOS\//, 'Edge'],
  [/OPiOS\/|OPT\//, 'Opera'],
  [/DuckDuckGo\//, 'DuckDuckGo'],
  [/GSA\//, 'Google'],
  [/Instagram/, 'Instagram'],
  [/FBAN|FBAV|FBIOS/, 'Facebook'],
  [/Messenger|FB_IAB\/MESSENGER/, 'Messenger'],
  [/TikTok|musical_ly|BytedanceWebview/, 'TikTok'],
];

function isIos({ userAgent, touchPoints }: BrowserSignals): boolean {
  if (/iPhone|iPod|iPad/.test(userAgent)) return true;
  // iPadOS asks for desktop pages and calls itself a Mac; a Mac has no touch screen.
  return /Macintosh/.test(userAgent) && touchPoints > 1;
}

export function browserHelpOf(signals: BrowserSignals): BrowserHelp {
  const ua = signals.userAgent;
  if (isIos(signals)) {
    for (const [token, app] of IOS_APPS) if (token.test(ua)) return { kind: 'iosApp', app };
    // Safari says "Version/… Mobile/… Safari/…"; an app's own web view drops "Version/" or "Safari/".
    if (/Version\/[\d.]+/.test(ua) && /Safari\//.test(ua)) return { kind: 'iosSafari' };
    return { kind: 'unknown' };
  }
  if (/Android/.test(ua)) {
    // Samsung Internet, or Chrome itself: not an in-app web view ("; wv)"), nor a browser built on Chrome that keeps
    // its own settings (Edge, Opera, Firefox, Yandex, Mi Browser, UC).
    if (/SamsungBrowser\//.test(ua)) return { kind: 'android' };
    if (/Chrome\//.test(ua) && !/; wv\)|EdgA\/|OPR\/|Firefox\/|YaBrowser\/|MiuiBrowser\/|UCBrowser\/|Instagram|FBAN|FBAV/.test(ua)) return { kind: 'android' };
  }
  return { kind: 'unknown' };
}

export function browserSignals(): BrowserSignals {
  if (typeof navigator === 'undefined') return { userAgent: '', touchPoints: 0 };
  return { userAgent: navigator.userAgent, touchPoints: navigator.maxTouchPoints };
}

// MARK: - The camera

/** Why the camera did not start, from the error getUserMedia gives. */
export type CameraProblem = 'denied' | 'none' | 'failed';

export function cameraProblem(error: unknown): CameraProblem {
  const name = typeof error === 'object' && error !== null && 'name' in error ? String(error.name) : '';
  if (name === 'NotAllowedError' || name === 'SecurityError' || name === 'PermissionDeniedError') return 'denied';
  if (name === 'NotFoundError' || name === 'OverconstrainedError' || name === 'DevicesNotFoundError' || name === 'NoCamera') return 'none';
  return 'failed';
}

/** The centre square of a camera frame: the selfie is square, like the outline she centres her face in. */
export function selfieCrop(width: number, height: number): { x: number; y: number; side: number } {
  const side = Math.max(1, Math.min(width, height));
  return { x: Math.floor((width - side) / 2), y: Math.floor((height - side) / 2), side };
}

/** The selfie is at most 720 px square and 400 KB: enough to know a face, small enough to seal with the signature. */
export const SELFIE_SIDE = 720;
export const MAX_SELFIE_BYTES = 400 * 1024;
