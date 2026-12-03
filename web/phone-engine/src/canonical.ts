// The shape of a stored number (decision B): plus, an assigned code, 7 to 15 ASCII digits. No metadata is needed, so links and
// lists can use it before any data is here.

export const MIN_DIGITS = 7;
export const MAX_DIGITS = 15;

/** The calling code a string of digits starts with. Codes are prefix free, so there is at most one. */
export function callingCodeOf(digits: string, isAssigned: (code: string) => boolean): string | null {
  for (let length = 1; length <= 3 && length <= digits.length; length += 1) {
    const code = digits.slice(0, length);
    if (isAssigned(code)) return code;
  }
  return null;
}

export function hasCanonicalShape(text: string, isAssigned: (code: string) => boolean): boolean {
  // The end is checked by length: in JavaScript "$" alone is already the end of the text, not of a line.
  return /^\+[1-9][0-9]{6,14}$/.test(text) && callingCodeOf(text.slice(1), isAssigned) !== null;
}
