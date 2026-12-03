// The telephone engine: one object, the same for the iPhone and the web. Every call is synchronous and never throws.
import { hasCanonicalShape } from './canonical';
import { edit } from './edit';
import { format, showNumber } from './format';
import { Numbering } from './numbering';
import { parse } from './parse';
import type {
  CodeData,
  CountryCode,
  EditInput,
  EditResult,
  FormatResult,
  ParseResult,
  PhoneIndex,
  Purpose,
  SameResult,
  Versions,
} from './types';
import { ENGINE, METADATA, RULES } from './versions';

export type {
  CodeData,
  CountryCode,
  EditAction,
  EditInput,
  EditResult,
  FormatResult,
  NumberKind,
  ParseResult,
  PhoneData,
  PhoneIndex,
  Purpose,
  Reason,
  SameResult,
  Versions,
} from './types';

export interface PhoneEngine {
  /** Makes one calling code readable. The iPhone adds all of them once, the web one when it is needed. */
  addData(callingCode: string, data: CodeData): void;
  hasData(callingCode: string): boolean;
  parse(text: string, country: string | null, purpose: Purpose): ParseResult;
  same(aText: string, aCountry: string | null, bText: string, bCountry: string | null, purpose: Purpose): SameResult;
  format(e164: string): FormatResult | null;
  edit(input: EditInput): EditResult;
  countries(): readonly CountryCode[];
  example(country: string, line: 'mobile' | 'fixed'): string | null;
  isCanonical(text: string): boolean;
  versions(): Versions;
}

/** The promise "never throws": a bug in a rule must not take the form down. */
function safely<T>(answer: () => T, otherwise: () => T): T {
  try {
    return answer();
  } catch {
    return otherwise();
  }
}

const asText = (value: unknown): string => (typeof value === 'string' ? value : '');

export function createEngine(index: PhoneIndex): PhoneEngine {
  const numbering = new Numbering(index);
  const countries = [...numbering.countryCodes]
    .map(([country, callingCode]) => ({ country, callingCode }))
    .sort((a, b) => (a.country < b.country ? -1 : 1));

  const parseSafely = (text: string, country: string | null, purpose: Purpose): ParseResult =>
    safely<ParseResult>(
      () => parse(numbering, asText(text), country, purpose),
      () => ({ ok: false, reason: 'engineUnavailable' }),
    );

  return {
    addData: (callingCode, data) => numbering.addData(callingCode, data),
    hasData: (callingCode) => numbering.dataOf(callingCode) !== undefined,
    parse: parseSafely,
    same(aText, aCountry, bText, bCountry, purpose) {
      const a = parseSafely(aText, aCountry, purpose);
      if (!a.ok) return a.reason === 'needsData' ? 'needsData' : 'unreadableFirst';
      const b = parseSafely(bText, bCountry, purpose);
      if (!b.ok && b.reason === 'needsData') return 'needsData';
      if (!b.ok) return 'unreadableSecond';
      return a.e164 === b.e164 ? 'same' : 'different';
    },
    format: (e164) =>
      safely(
        () => format(numbering, asText(e164)),
        () => null,
      ),
    edit(input) {
      const text = asText(input.text);
      const replacement = asText(input.replacement);
      return safely(
        () => edit(numbering, { ...input, text, replacement }),
        () => ({
          text: text.slice(0, input.start) + replacement + text.slice(input.end),
          start: input.start + replacement.length,
          end: input.start + replacement.length,
          country: input.country,
          chosen: input.chosen,
          isInternational: false,
          callingCode: null,
          needsData: null,
        }),
      );
    },
    countries: () => countries,
    example: (country, line) =>
      safely(
        () => {
          const code = numbering.codeOfCountry(country);
          const digits =
            code === null ? undefined : numbering.dataOf(code)?.examples[country]?.[line === 'mobile' ? 0 : 1];
          return code === null || digits === undefined || digits === ''
            ? null
            : showNumber(numbering, code, digits, country).national;
        },
        () => null,
      ),
    isCanonical: (text) => hasCanonicalShape(asText(text), numbering.isAssigned),
    versions: () => ({ engine: ENGINE, metadata: METADATA, rules: RULES }),
  };
}
