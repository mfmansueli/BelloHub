// The fixed interface of docs/plans/phone/plan.md section 2. Every index is a UTF-16 unit of the text given.

export type Purpose = 'client' | 'business';
export type NumberKind = 'fixed' | 'mobile' | 'fixedOrMobile' | 'voip' | 'personal' | 'business';

export type Reason =
  | 'empty'
  | 'incomplete'
  | 'tooShort'
  | 'tooLong'
  | 'inputTooLong'
  | 'unsupportedText'
  | 'extension'
  | 'multiplePlus'
  | 'multipleNumbers'
  | 'unknownCallingCode'
  | 'nonGeographic'
  | 'noCountry'
  | 'ambiguousPrefix'
  | 'invalidForCountry'
  | 'notAContactType'
  | 'needsData'
  | 'engineUnavailable';

export interface ParseSuccess {
  readonly ok: true;
  readonly e164: string;
  /** The chosen country when it shares the code, else the only country the number fits, else null. */
  readonly country: string | null;
  /** What the metadata alone would say. */
  readonly metadataCountry: string | null;
  readonly callingCode: string;
  readonly kind: NumberKind;
  readonly national: string;
  readonly international: string;
}

export interface ParseFailure {
  readonly ok: false;
  readonly reason: Reason;
  readonly callingCode?: string;
}

export type ParseResult = ParseSuccess | ParseFailure;

/** `needsData` is web only: load the codes (`parse` names them) and ask again. */
export type SameResult = 'same' | 'different' | 'unreadableFirst' | 'unreadableSecond' | 'needsData';

export interface FormatResult {
  readonly country: string | null;
  readonly callingCode: string;
  readonly national: string;
  readonly international: string;
  /** Web only: the code whose data would give the country's own grouping. */
  readonly needsData: string | null;
}

export type EditAction = 'insert' | 'backspace' | 'deleteForward' | 'paste' | 'autofill' | 'cut' | 'replaceAll';

export interface EditInput {
  readonly text: string;
  /** The selection before the edit. For `replaceAll` it is the caret in `replacement`, the new text. */
  readonly start: number;
  readonly end: number;
  readonly replacement: string;
  readonly action: EditAction;
  readonly country: string | null;
  readonly chosen: boolean;
  /** The country the field starts in: what the control goes back to when a text without its plus names none. */
  readonly suggested?: string | null;
}

export interface EditResult {
  readonly text: string;
  readonly start: number;
  readonly end: number;
  readonly country: string | null;
  readonly chosen: boolean;
  /** The text carries its own country code. */
  readonly isInternational: boolean;
  /** What the control shows: the code of the text, else of the country. */
  readonly callingCode: string | null;
  /** Web only: the code to load, after which the same text can be formatted. */
  readonly needsData: string | null;
}

export interface CountryCode {
  readonly country: string;
  readonly callingCode: string;
}

export interface Versions {
  readonly engine: string;
  readonly metadata: string;
  readonly rules: number;
}

/** One country in the library's own minified form. */
export type CountryMetadata = readonly unknown[];

/** Everything the engine needs for one calling code; the library reads it as if it were the whole world. */
export interface CodeData {
  readonly version: number;
  readonly country_calling_codes: Readonly<Record<string, readonly string[]>>;
  readonly countries: Readonly<Record<string, CountryMetadata>>;
  readonly nonGeographic?: Readonly<Record<string, CountryMetadata>>;
  /** Google's example national numbers: mobile, then fixed ('' when there is none). */
  readonly examples: Readonly<Record<string, readonly [mobile: string, fixed: string]>>;
}

export interface PhoneIndex {
  /** Calling code to its countries, the main one first. */
  readonly codes: Readonly<Record<string, readonly string[]>>;
  readonly nonGeographic: readonly string[];
}

export interface PhoneData {
  readonly versions: Versions;
  readonly index: PhoneIndex;
  readonly codes: Readonly<Record<string, CodeData>>;
}
