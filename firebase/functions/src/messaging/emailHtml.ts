/**
 * The HTML twin of a plain-text email. Mail providers (Outlook above all) trust a message that carries both a text
 * and a simple HTML part more than a text-only one from a new sender, so every email goes out as both. It is built from
 * the same text: no template per language, no images, no tracking pixel, no styles from outside. Everything is
 * escaped, a six-digit verification code is shown large, and an address is never the text of a link: a screen reader
 * would spell it character by character (accessibility-excellence.md §2.8). The plain-text part keeps the address.
 *
 * Branded with the web tokens (owner, 2026-10-11): ivory page, graphite text, the orange `rose-text` for links. Two
 * optional parts the text cannot express: where she works as a small box after the first paragraph, and the personal
 * link as a button-looking link ("Change or cancel") in place of the address.
 *
 * Beyond AA (wave 5, AX-W): the message is one `role="article"` named by its subject (what Apple Mail and screen
 * readers in webmail announce), a hidden preheader sets the inbox preview, `color-scheme` declares light and dark with
 * a dark block from the web dark tokens (a client that strips the block falls back to light, which passes on its own),
 * and no text is under 14 px.
 */

import type { EmailPlace } from './emailPlace.js';

const ESCAPES: Record<string, string> = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };

/** Web tokens (web/src/styles/tokens.generated.css), light: --ivory, --surface, --ink, --ink-2, --rose-text, --action, --on-action. */
export const EMAIL_COLORS = {
  page: '#FAFAF9',
  surface: '#FFFFFF',
  ink: '#141414',
  ink2: '#5A5A58',
  link: '#BF3E0A',
  action: '#E84A10',
  onAction: '#141414'
} as const;

/** The same roles from the web dark tokens: --bg, --surface, --ink, --ink-2, --rose-text, --action, --on-action. */
export const EMAIL_DARK_COLORS = {
  page: '#0E0E0E',
  surface: '#1A1A1A',
  ink: '#F5F5F4',
  ink2: '#ABABA8',
  link: '#FF8A5C',
  action: '#FF6B33',
  onAction: '#141414'
} as const;

/** The smallest text size in any part of the HTML (low vision; accessibility-excellence.md §2.8). */
export const EMAIL_MIN_FONT_PX = 14;

export interface EmailHtmlExtras {
  place?: EmailPlace | undefined;
  /** The personal link: its address is shown as this button instead. */
  action?: { label: string; url: string } | undefined;
  /** The words on any other link (the booking page), so a screen reader never spells an address. */
  linkLabel?: string | undefined;
  /** The inbox preview line. Without one, the first paragraph (what a mail app would show anyway, minus the address). */
  preheader?: string | undefined;
}

export function escapeHtml(value: string): string {
  return value.replace(/[&<>"']/g, (character) => ESCAPES[character] ?? character);
}

// Bidi isolates and marks are never part of an address: in Arabic text one may sit right after a link (docs/07 section 7).
const URL_PATTERN = /https?:\/\/[^\s<>"'\u200e\u200f\u2066-\u2069]+/g;
const BIDI_MARKS = /[\u200e\u200f\u2066-\u2069]/g;
const TRAILING_PUNCTUATION = /[.,;:!?)\]]+$/;
const CODE_PATTERN = /(?<![\w-])\d{6}(?![\w-])/g;
const LINK_STYLE = `color:${EMAIL_COLORS.link}`;
// After the preheader: invisible joiners and spaces, so the preview stops there instead of running into the body.
const PREVIEW_STOP = '&#847;&zwnj;&nbsp;'.repeat(40);

function splitTrailing(match: string): { address: string; trailing: string } {
  const trailing = TRAILING_PUNCTUATION.exec(match)?.[0] ?? '';
  return { address: trailing ? match.slice(0, match.length - trailing.length) : match, trailing };
}

function hostOf(address: string): string {
  try {
    return new URL(address).host;
  } catch {
    return address;
  }
}

function buttonHtml(label: string, url: string): string {
  return (
    `<p style="margin:0 0 16px"><a class="bh-action" href="${escapeHtml(url)}" style="display:inline-block;padding:12px 20px;` +
    `background:${EMAIL_COLORS.action};color:${EMAIL_COLORS.onAction};border-radius:12px;font-size:16px;font-weight:600;` +
    `text-decoration:none">${escapeHtml(label)}</a></p>`
  );
}

function labelFor(address: string, extras: EmailHtmlExtras): string {
  if (extras.action?.url === address) return extras.action.label;
  return extras.linkLabel ?? hostOf(address);
}

/** A line that holds only an address (every template puts its link on a line of its own). */
function addressLine(line: string): string | null {
  const bare = line.replace(BIDI_MARKS, '').trim();
  if (!/^https?:\/\/\S+$/.test(bare)) return null;
  return splitTrailing(bare).address;
}

function inlineHtml(text: string, extras: EmailHtmlExtras): string {
  const linked = escapeHtml(text).replace(URL_PATTERN, (match) => {
    const { address, trailing } = splitTrailing(match);
    // `address` is escaped already; the label is escaped here.
    const label = escapeHtml(labelFor(address.replace(/&amp;/g, '&'), extras));
    return `<a class="bh-link" href="${address}" style="${LINK_STYLE}">${label}</a>${trailing}`;
  });
  return linked.replace(
    CODE_PATTERN,
    (code) => `<strong style="font-size:26px;letter-spacing:3px;white-space:nowrap">${code}</strong>`
  );
}

/** One paragraph of the text: its words as a paragraph, then each address line as a button. */
function paragraphToHtml(paragraph: string, extras: EmailHtmlExtras): string {
  const words: string[] = [];
  const buttons: string[] = [];
  for (const line of paragraph.split(/\r?\n/)) {
    const address = addressLine(line);
    if (address === null) words.push(line);
    else buttons.push(buttonHtml(labelFor(address, extras), address));
  }
  const text = words.join('\n').trim();
  const body = text === '' ? '' : `<p style="margin:0 0 16px;font-size:16px;line-height:1.55">${inlineHtml(text, extras).replace(/\r?\n/g, '<br>')}</p>`;
  return body + buttons.join('');
}

function placeHtml(place: EmailPlace): string {
  const links = place.links
    .map((link) => `<a class="bh-link" href="${escapeHtml(link.url)}" style="${LINK_STYLE};font-weight:600">${escapeHtml(link.label)}</a>`)
    .join(' &nbsp;·&nbsp; ');
  return [
    `<div class="bh-surface" style="margin:0 0 16px;padding:12px 16px;background:${EMAIL_COLORS.surface};border-radius:12px">`,
    `<p class="bh-ink2" style="margin:0 0 4px;font-size:14px;font-weight:600;color:${EMAIL_COLORS.ink2}">${escapeHtml(place.title)}</p>`,
    `<p style="margin:0;font-size:16px;line-height:1.5">${place.lines.map(escapeHtml).join('<br>')}</p>`,
    place.directions
      ? `<p class="bh-ink2" style="margin:4px 0 0;font-size:14px;line-height:1.5;color:${EMAIL_COLORS.ink2}">${escapeHtml(place.directions)}</p>`
      : '',
    links === '' ? '' : `<p style="margin:8px 0 0;font-size:15px;line-height:1.6">${links}</p>`,
    '</div>'
  ].join('');
}

/** Light is inline (the default every client keeps); dark overrides it where the client honours the media query. */
function darkStyles(): string {
  const dark = EMAIL_DARK_COLORS;
  return [
    '<style>',
    ':root{color-scheme:light dark;supported-color-schemes:light dark}',
    '@media (prefers-color-scheme: dark){',
    `.bh-page{background:${dark.page}!important;color:${dark.ink}!important}`,
    `.bh-surface{background:${dark.surface}!important}`,
    `.bh-ink2{color:${dark.ink2}!important}`,
    `.bh-link{color:${dark.link}!important}`,
    `.bh-action{background:${dark.action}!important;color:${dark.onAction}!important}`,
    '}',
    '</style>'
  ].join('');
}

/**
 * The first paragraph as plain words: no address, no line breaks. Four templates lead into their link with a colon
 * ("You can choose another time here:"); without the address the colon would dangle in the inbox preview, so it
 * becomes the language's full stop (copywriter, w5-copy3: no template needs a preheader of its own).
 */
function defaultPreheader(text: string, lang: string): string {
  const first = text.trim().split(/\n{2,}/)[0] ?? '';
  const words = first
    .split(/\r?\n/)
    .filter((line) => addressLine(line) === null)
    .join(' ')
    .replace(URL_PATTERN, '')
    .replace(/\s+/g, ' ')
    .trim();
  return words.replace(/\s*:$/, lang === 'hi' ? '।' : '.');
}

export function emailHtml(subject: string, text: string, lang = 'en', extras: EmailHtmlExtras = {}): string {
  const blocks: string[] = [];
  text
    .trim()
    .split(/\n{2,}/)
    .forEach((paragraph, index) => {
      blocks.push(paragraphToHtml(paragraph, extras));
      if (index === 0 && extras.place) blocks.push(placeHtml(extras.place));
    });
  const direction = lang === 'ar' ? ' dir="rtl"' : '';
  const language = escapeHtml(lang);
  const preheader = (extras.preheader ?? defaultPreheader(text, lang)).trim();
  return [
    '<!doctype html>',
    `<html lang="${language}"${direction}><head><meta charset="utf-8">`,
    '<meta name="viewport" content="width=device-width, initial-scale=1">',
    '<meta name="color-scheme" content="light dark"><meta name="supported-color-schemes" content="light dark">',
    `<title>${escapeHtml(subject)}</title>${darkStyles()}</head>`,
    `<body class="bh-page" style="margin:0;padding:24px 16px;background:${EMAIL_COLORS.page};color:${EMAIL_COLORS.ink};`,
    'font-family:-apple-system,BlinkMacSystemFont,\'Segoe UI\',Helvetica,Arial,sans-serif">',
    preheader === ''
      ? ''
      : `<div aria-hidden="true" style="display:none;max-height:0;max-width:0;overflow:hidden;opacity:0;mso-hide:all">${escapeHtml(preheader)}${PREVIEW_STOP}</div>`,
    `<div role="article" aria-roledescription="email" aria-label="${escapeHtml(subject)}" lang="${language}"${direction} style="max-width:480px;margin:0 auto">`,
    blocks.join(''),
    `<p class="bh-ink2" style="margin:24px 0 0;font-size:${EMAIL_MIN_FONT_PX}px;color:${EMAIL_COLORS.ink2}">Bello Hub</p>`,
    '</div></body></html>'
  ].join('');
}
