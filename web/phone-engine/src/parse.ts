// Text to number. The strict text rules are in clean.ts, the prefix policy (decision E, D155) is here.
import { clean } from './clean';
import { countryOf, kindOf, type Numbering, type Reading } from './numbering';
import { showNumber } from './format';
import type { ParseResult, Purpose, Reason } from './types';

interface Candidate {
  readonly reading: Reading;
  /** A reading that is not accepted on its own still counts as a second meaning. */
  readonly accepted: boolean;
  /** The digits after the international prefix it starts with; null for a number of the chosen country. */
  readonly international: string | null;
}

/** What a text with no plus means in the chosen country. */
interface NationalReading {
  readonly reading: Reading;
  /** The digits a plus would stand before; null when the text is a national number, or none. */
  readonly international: string | null;
}

const failure = (reason: Reason, callingCode: string | null = null): ParseResult =>
  callingCode === null ? { ok: false, reason } : { ok: false, reason, callingCode };

export function parse(numbering: Numbering, text: string, country: string | null, purpose: Purpose): ParseResult {
  const cleaned = clean(text);
  if (!cleaned.ok) return failure(cleaned.reason);
  if (cleaned.international)
    return finish(numbering, readInternational(numbering, cleaned.digits, country), country, purpose);
  const code = numbering.codeOfCountry(country);
  if (code === null || country === null) return failure('noCountry');
  return finish(numbering, readNational(numbering, cleaned.digits, country, code).reading, country, purpose);
}

/** Digits after a plus. */
export function readInternational(numbering: Numbering, digits: string, country: string | null): Reading {
  const split = numbering.split(digits);
  if (split.state !== 'code')
    return { ok: false, code: null, reason: split.state === 'unfinished' ? 'incomplete' : 'unknownCallingCode' };
  if (numbering.isNonGeographic(split.code)) return { ok: false, code: split.code, reason: 'nonGeographic' };
  if (numbering.dataOf(split.code) === undefined) return { ok: false, code: split.code, reason: 'needsData' };
  return numbering.read(split.code, split.rest, country);
}

/** Digits with no plus. The data of `code`, the country's own, may be missing. */
export function readNational(numbering: Numbering, digits: string, country: string, code: string): NationalReading {
  const none = (reason: Reason): NationalReading => ({ reading: { ok: false, code, reason }, international: null });
  if (numbering.dataOf(code) === undefined) return none('needsData');
  const national: Candidate = {
    reading: numbering.read(code, digits, country),
    accepted: true,
    international: null,
  };
  const international = internationalPrefixes(numbering, digits, country);
  const candidates: Candidate[] = [national, ...international];
  // The country's own code typed with no plus (55 11 ...). It only wins when the national reading is not a number.
  if (digits.startsWith(code) && digits.length > code.length)
    candidates.push({
      reading: numbering.read(code, digits.slice(code.length), country),
      accepted: true,
      international: null,
    });

  const waiting = candidates.find(({ reading }) => !reading.ok && reading.reason === 'needsData');
  if (waiting !== undefined) return waiting;
  const numbers = new Map<string, Candidate>();
  for (const candidate of candidates) {
    if (!candidate.reading.ok) continue;
    const before = numbers.get(candidate.reading.e164);
    if (before === undefined || !before.accepted) numbers.set(candidate.reading.e164, candidate);
  }
  const [only, second] = [...numbers.values()];
  if (only !== undefined) return second === undefined && only.accepted ? only : none('ambiguousPrefix');
  // Nothing fits. A text that begins like an international call asks for the plus, unless its code already says more.
  if (digits.length > 4 && (digits.startsWith('00') || international.length > 0)) {
    return international.find((candidate) => candidate.accepted) ?? none('ambiguousPrefix');
  }
  return national;
}

/** Every way the text can begin with the chosen country's own international prefix. */
function internationalPrefixes(numbering: Numbering, digits: string, country: string): Candidate[] {
  const { pattern, preferred } = numbering.idd(country);
  if (pattern === '') return [];
  const whole = new RegExp(`^(?:${pattern})$`);
  // A prefix made of digits only is the country's own; a pattern with carriers (Brazil's 00 + 15) is not.
  const literals = new Set([pattern, preferred, '00'].filter((prefix) => /^\d+$/.test(prefix) && whole.test(prefix)));
  const candidates: Candidate[] = [];
  const add = (prefix: string, accepted: boolean): void => {
    const rest = digits.slice(prefix.length);
    if (!rest.startsWith('0'))
      candidates.push({ reading: readInternational(numbering, rest, country), accepted, international: rest });
  };
  for (const literal of literals) if (digits.startsWith(literal)) add(literal, true);
  // People write 00 everywhere, so it is always a possible meaning: Guyana's own prefix is 001, and 0012015550123 could
  // be +1 201 or +20. Brazil dials 00 + carrier, yet 0055 has always been typed there for +55, so that one form counts.
  if (digits.startsWith('00') && !literals.has('00')) add('00', country === 'BR' && digits.startsWith('0055'));
  const longest = new RegExp(`^(?:${pattern})`).exec(digits)?.[0];
  if (longest !== undefined && !literals.has(longest)) add(longest, false);
  return candidates;
}

function finish(numbering: Numbering, reading: Reading, chosen: string | null, purpose: Purpose): ParseResult {
  if (!reading.ok) return failure(reading.reason, reading.code);
  const metadataCountry = numbering.metadataCountry(reading.code, reading.nationalNumber);
  const country = countryOf(reading, chosen, numbering);
  const fit =
    reading.fits.find((each) => each.country === country) ??
    reading.fits.find((each) => each.country === metadataCountry) ??
    reading.fits[0];
  const kind = fit === undefined ? null : kindOf(fit.type, purpose);
  if (kind === null) return failure('notAContactType', reading.code);
  const { national, international } = showNumber(numbering, reading.code, reading.nationalNumber, country);
  return {
    ok: true,
    e164: reading.e164,
    country,
    metadataCountry,
    callingCode: reading.code,
    kind,
    national,
    international,
  };
}
