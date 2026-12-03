// What a phone field holds: the text as it is shown and the country beside it. The number is read from both when the
// form is sent, so an older number can never stay behind the text.

export interface PhoneEntry {
  readonly text: string;
  /** ISO code, or null when no country is chosen and none is sure. */
  readonly country: string | null;
  /** She picked the country, or it came with a stored number: a typed code does not replace one that fits. */
  readonly chosen: boolean;
}

export function emptyPhone(country: string | null): PhoneEntry {
  return { text: '', country, chosen: false };
}

/** A field opened again with what was kept: an empty one always has the country it starts in. */
export function keptPhone(entry: PhoneEntry, suggested: string | null): PhoneEntry {
  return entry.country === null && entry.text.trim() === '' ? emptyPhone(suggested) : entry;
}

export const samePhoneEntry = (a: PhoneEntry, b: PhoneEntry): boolean => a.text === b.text && a.country === b.country;
