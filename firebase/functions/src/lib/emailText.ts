// SEC-01: the professional's own words (her name, a service name) travel in e-mails from our domain to addresses she
// typed. A mail app turns anything that looks like an address into a link, so text like "Pay at evil.example" would
// become a phishing link signed by mail.bellohub.app. Free text is made inert before it goes into a template: a dot
// between two letters or digits becomes a one-dot leader (U+2024, it looks the same), `@` the full-width at sign
// (U+FF20) and `://` loses its slashes, so nothing in it can be detected as a web or mail address. The real link of
// the e-mail is added by the template, never from her text.

const DOT = String.fromCharCode(0x2024);
const AT = String.fromCharCode(0xff20);

/** The text as it reads, with nothing a mail app could turn into a link. */
export function plainText(value: string): string {
  return value
    .replace(/:\/\//g, ': ')
    .replace(/([\p{L}\p{N}])\.(?=[\p{L}\p{N}])/gu, `$1${DOT}`)
    .replace(/@/g, AT);
}
