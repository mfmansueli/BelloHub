// The line under the field: an example of a number for the country, and the area code where a person often leaves it
// out of her own number.

const ASKS_AREA_CODE: ReadonlySet<string> = new Set(['AR', 'BR', 'CA', 'MX', 'US']);

/** A number that is never split at the end of a line, unless it alone is wider than the line. */
export function unbroken(number: string): string {
  return number.replace(/ /g, '\u{a0}').replace(/-/g, '-\u{2060}');
}

export function asksAreaCode(country: string): boolean {
  return ASKS_AREA_CODE.has(country);
}
