// The countries of the telephone control: the engine's own list (decision I), so the page, the app and the engine can
// never offer different ones. The names come from the browser in the reader's language.

import { PHONE_INDEX } from '../../../phone-engine/generated/phoneIndex.generated';
import { filterChoices } from '../choiceSearch';
import { toAsciiDigits } from '../digits';

export interface PhoneCountry {
  /** ISO 3166-1 alpha-2. */
  readonly country: string;
  /** Digits only, no plus. */
  readonly callingCode: string;
}

export const PHONE_COUNTRIES: readonly PhoneCountry[] = Object.entries(PHONE_INDEX.codes)
  .flatMap(([callingCode, countries]) => countries.map((country) => ({ country, callingCode })))
  .sort((a, b) => (a.country < b.country ? -1 : 1));

const CODES: ReadonlyMap<string, string> = new Map(PHONE_COUNTRIES.map(({ country, callingCode }) => [country, callingCode]));

/** A country of the list, or null: an unknown value is never replaced by another country. */
export function toPhoneCountry(value: unknown): string | null {
  return typeof value === 'string' && CODES.has(value) ? value : null;
}

export function callingCodeOfCountry(country: string | null): string | null {
  return country === null ? null : (CODES.get(country) ?? null);
}

// One Intl.DisplayNames per language: making one for each of 245 names was most of the cost of the list.
const namers = new Map<string, (country: string) => string>();

/** The country's name in `locale`, or its ISO code when the browser has no name for it. */
export function countryNames(locale: string): (country: string) => string {
  let name = namers.get(locale);
  if (name === undefined) {
    let names: Intl.DisplayNames | null = null;
    try {
      names = new Intl.DisplayNames([locale], { type: 'region' });
    } catch {
      // A browser without the data shows the ISO codes.
    }
    const known = new Map<string, string>();
    name = (country) => {
      let found = known.get(country);
      if (found === undefined) {
        found = names?.of(country) ?? country;
        known.set(country, found);
      }
      return found;
    };
    namers.set(locale, name);
  }
  return name;
}

export interface CountryChoice extends PhoneCountry {
  readonly name: string;
}

const sorted = new Map<string, readonly CountryChoice[]>();

/** The suggested country first, then every other one by name. */
export function countryChoices(locale: string, suggested: string | null): readonly CountryChoice[] {
  let all = sorted.get(locale);
  if (all === undefined) {
    const name = countryNames(locale);
    const collator = new Intl.Collator(locale);
    all = PHONE_COUNTRIES.map((entry) => ({ ...entry, name: name(entry.country) })).sort((a, b) => collator.compare(a.name, b.name));
    sorted.set(locale, all);
  }
  const first = all.find((choice) => choice.country === suggested);
  return first === undefined ? all : [first, ...all.filter((choice) => choice !== first)];
}

/** By name, or by calling code ("+55", "55"); an exact code comes before the longer codes that contain it. */
export function filterCountries(choices: readonly CountryChoice[], query: string, locale: string): readonly CountryChoice[] {
  const text = toAsciiDigits(query.trim());
  const code = /^\+?(\d+)$/.exec(text)?.[1];
  if (code === undefined) return filterChoices(choices, text, (choice) => choice.name, locale);
  const exact = choices.filter((choice) => choice.callingCode === code);
  return [...exact, ...choices.filter((choice) => choice.callingCode !== code && choice.callingCode.startsWith(code))];
}
