// The only file that calls libphonenumber-js to read a number. It always gets the data of one calling code, so an
// answer is the same whether the world is loaded (iPhone) or one code at a time (web).
import { parsePhoneNumberFromString, PhoneNumber, type MetadataJson } from 'libphonenumber-js/core';

import { callingCodeOf, MAX_DIGITS, MIN_DIGITS } from './canonical';
import type { CodeData, CountryMetadata, NumberKind, PhoneIndex, Purpose, Reason } from './types';

export interface Fit {
  readonly country: string;
  readonly type: string;
}

/** Digits read as one number: which countries of the code it fits, or why it is none. */
export type Reading =
  | {
      readonly ok: true;
      readonly code: string;
      readonly nationalNumber: string;
      readonly e164: string;
      readonly fits: readonly Fit[];
    }
  | { readonly ok: false; readonly code: string | null; readonly reason: Reason };

type CodeSplit =
  | { readonly state: 'code'; readonly code: string; readonly rest: string }
  | { readonly state: 'unfinished' | 'unknown' };

const CLIENT_KINDS: Readonly<Record<string, NumberKind>> = {
  FIXED_LINE: 'fixed',
  MOBILE: 'mobile',
  FIXED_LINE_OR_MOBILE: 'fixedOrMobile',
  VOIP: 'voip',
  PERSONAL_NUMBER: 'personal',
};
/** Decision F: her own "WhatsApp for clients" can also be a company line. */
const BUSINESS_KINDS: Readonly<Record<string, NumberKind>> = {
  ...CLIENT_KINDS,
  UAN: 'business',
  SHARED_COST: 'business',
  TOLL_FREE: 'business',
};

export function kindOf(type: string, purpose: Purpose): NumberKind | null {
  return (purpose === 'business' ? BUSINESS_KINDS : CLIENT_KINDS)[type] ?? null;
}

/**
 * Hand rules, each with fixtures: a South African mobile has 9 digits (the metadata also lists 5 to 8), and every
 * Colombian line has 10 since CRC 5826 of 2019 (the metadata keeps the old 8-digit form of 604 6xxxxxx).
 */
function breaksHandRule(country: string, type: string, length: number): boolean {
  return (
    (country === 'ZA' && type === 'MOBILE' && length !== 9) ||
    (country === 'CO' && type === 'FIXED_LINE' && length !== 10)
  );
}

// The published types only know the form (E.164, metadata), which would read the number again; this one takes it as is.
const LibraryNumber = PhoneNumber as unknown as new (
  countryOrCode: string,
  nationalNumber: string,
  metadata: MetadataJson,
) => PhoneNumber;

const library = (data: Pick<CodeData, 'version' | 'country_calling_codes' | 'countries'>): MetadataJson =>
  data as unknown as MetadataJson;

function field(metadata: CountryMetadata, position: number): string {
  const value = metadata[position];
  return typeof value === 'string' ? value : '';
}

export class Numbering {
  private readonly data = new Map<string, CodeData>();
  private readonly codeByCountry = new Map<string, string>();
  private readonly nonGeographic: ReadonlySet<string>;

  constructor(readonly index: PhoneIndex) {
    this.nonGeographic = new Set(index.nonGeographic);
    for (const [code, countries] of Object.entries(index.codes))
      for (const country of countries) this.codeByCountry.set(country, code);
  }

  addData(code: string, data: CodeData): void {
    this.data.set(code, data);
  }

  dataOf(code: string): CodeData | undefined {
    return this.data.get(code);
  }

  /** Null for a country that is not in the list, whatever its shape (plan-review section 3, item 8). */
  codeOfCountry(country: unknown): string | null {
    return typeof country === 'string' ? (this.codeByCountry.get(country) ?? null) : null;
  }

  countriesOf(code: string): readonly string[] {
    return this.index.codes[code] ?? [];
  }

  get countryCodes(): IterableIterator<[string, string]> {
    return this.codeByCountry.entries();
  }

  isAssigned = (code: string): boolean =>
    Object.prototype.hasOwnProperty.call(this.index.codes, code) || this.nonGeographic.has(code);

  isNonGeographic(code: string): boolean {
    return this.nonGeographic.has(code);
  }

  split(digits: string): CodeSplit {
    const code = callingCodeOf(digits, this.isAssigned);
    if (code !== null) return { state: 'code', code, rest: digits.slice(code.length) };
    const couldGrow =
      digits.length < 3 &&
      [...Object.keys(this.index.codes), ...this.nonGeographic].some((assigned) => assigned.startsWith(digits));
    return { state: couldGrow ? 'unfinished' : 'unknown' };
  }

  metadataOf(country: string): CountryMetadata | null {
    const code = this.codeByCountry.get(country);
    return (code === undefined ? undefined : this.data.get(code)?.countries[country]) ?? null;
  }

  idd(country: string): { readonly pattern: string; readonly preferred: string } {
    const metadata = this.metadataOf(country);
    return metadata === null
      ? { pattern: '', preferred: '' }
      : { pattern: field(metadata, 1), preferred: field(metadata, 12) };
  }

  possibleLengths(country: string): readonly number[] {
    const lengths = this.metadataOf(country)?.[3];
    return Array.isArray(lengths) ? lengths.filter((length): length is number => typeof length === 'number') : [];
  }

  /** The countries of the code whose plan has this national number. */
  fits(code: string, nationalNumber: string): readonly Fit[] {
    const data = this.data.get(code);
    if (data === undefined) return [];
    return this.countriesOf(code).flatMap((country) => {
      const type = new LibraryNumber(country, nationalNumber, library(data)).getType();
      return type === undefined || breaksHandRule(country, type, nationalNumber.length) ? [] : [{ country, type }];
    });
  }

  /** The national number without its trunk or carrier prefix, by the rules of one country. */
  private withoutNationalPrefix(code: string, country: string, digits: string): string {
    const data = this.data.get(code);
    const metadata = data?.countries[country];
    if (data === undefined || metadata === undefined) return digits;
    // Given "+code" and one country only, the library has nothing to decide but that country's national prefix.
    const alone = {
      version: data.version,
      country_calling_codes: { [code]: [country] },
      countries: { [country]: metadata },
    };
    return (
      parsePhoneNumberFromString(`+${code}${digits}`, { extract: false }, library(alone))?.nationalNumber ?? digits
    );
  }

  /** Reads the digits after a calling code whose data is loaded. `country` is the one whose prefixes apply. */
  read(code: string, digits: string, country: string | null): Reading {
    const list = this.countriesOf(code);
    const ruled = country !== null && list.includes(country) ? country : list[0];
    if (ruled === undefined) return { ok: false, code, reason: 'nonGeographic' };
    if (digits === '') return { ok: false, code, reason: 'incomplete' };
    const nationalNumber = this.withoutNationalPrefix(code, ruled, digits);
    const e164 = `+${code}${nationalNumber}`;
    const fits = this.fits(code, nationalNumber);
    if (fits.length === 0) return { ok: false, code, reason: this.whyNot(code, nationalNumber, ruled) };
    const length = e164.length - 1;
    if (length > MAX_DIGITS) return { ok: false, code, reason: 'tooLong' };
    if (length < MIN_DIGITS) return { ok: false, code, reason: 'tooShort' };
    // A last guard: what was typed must end with the number it became. Argentina's 15 and 9 pass it too.
    if (!digits.endsWith(nationalNumber.slice(-6))) return { ok: false, code, reason: 'ambiguousPrefix' };
    return { ok: true, code, nationalNumber, e164, fits };
  }

  private whyNot(code: string, nationalNumber: string, country: string): Reason {
    const lengths = this.countriesOf(code).flatMap((each) => this.possibleLengths(each));
    if (lengths.length > 0 && nationalNumber.length > Math.max(...lengths)) return 'tooLong';
    if (this.canGrow(code, nationalNumber, country)) return 'incomplete';
    return lengths.length > 0 && nationalNumber.length < Math.min(...lengths) ? 'tooShort' : 'invalidForCountry';
  }

  /**
   * Whether more digits could make it a number of this country: "not complete" instead of "not used". It only chooses
   * the words, so trying ten fillings of each possible length is enough.
   */
  private canGrow(code: string, nationalNumber: string, country: string): boolean {
    const data = this.data.get(code);
    if (data === undefined) return false;
    return this.possibleLengths(country)
      .filter((length) => length > nationalNumber.length)
      .some((length) =>
        Array.from({ length: 10 }, (_, digit) => String(digit).repeat(length - nationalNumber.length)).some(
          (filling) => {
            const type = new LibraryNumber(country, nationalNumber + filling, library(data)).getType();
            return type !== undefined && kindOf(type, 'client') !== null && !breaksHandRule(country, type, length);
          },
        ),
      );
  }

  /** What the metadata alone calls the number's country. */
  metadataCountry(code: string, nationalNumber: string): string | null {
    const data = this.data.get(code);
    if (data === undefined) return null;
    const list = this.countriesOf(code);
    if (list.length === 1) return list[0] ?? null;
    const found = parsePhoneNumberFromString(`+${code}${nationalNumber}`, { extract: false }, library(data));
    return found?.number === `+${code}${nationalNumber}` ? (found.country ?? null) : null;
  }

  /** The library's own grouping, or plain digits when the data is missing or would show other digits. */
  grouped(
    code: string,
    nationalNumber: string,
    country: string | null,
    style: 'NATIONAL' | 'INTERNATIONAL',
  ): string | null {
    const data = this.data.get(code);
    if (data === undefined) return null;
    const number = new LibraryNumber(country ?? code, nationalNumber, library(data));
    const shown = number.format(style);
    return style === 'INTERNATIONAL' && shown.replace(/\D/g, '') !== code + nationalNumber ? null : shown;
  }
}

/** The country a reading belongs to: the chosen one when it shares the code, else the only one it fits. */
export function countryOf(
  reading: { readonly code: string; readonly fits: readonly Fit[] },
  chosen: string | null,
  numbering: Numbering,
): string | null {
  const list = numbering.countriesOf(reading.code);
  if (chosen !== null && list.includes(chosen)) return chosen;
  return surelyCountry(reading);
}

export function surelyCountry(reading: { readonly fits: readonly Fit[] }): string | null {
  return reading.fits.length === 1 ? (reading.fits[0]?.country ?? null) : null;
}
