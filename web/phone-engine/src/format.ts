// A stored number as people read it. No hidden marks: the screen adds its own.
import { callingCodeOf, hasCanonicalShape } from './canonical';
import { surelyCountry, type Numbering } from './numbering';
import type { FormatResult } from './types';

const inThrees = (digits: string): string => digits.replace(/(\d{3})(?=\d)/g, '$1 ');

export function showNumber(
  numbering: Numbering,
  code: string,
  nationalNumber: string,
  country: string | null,
): { national: string; international: string } {
  return {
    national: numbering.grouped(code, nationalNumber, country, 'NATIONAL') ?? inThrees(nationalNumber),
    international:
      numbering.grouped(code, nationalNumber, country, 'INTERNATIONAL') ?? `+${code} ${inThrees(nationalNumber)}`,
  };
}

export function format(numbering: Numbering, e164: string): FormatResult | null {
  if (!hasCanonicalShape(e164, numbering.isAssigned)) return null;
  const digits = e164.slice(1);
  const code = callingCodeOf(digits, numbering.isAssigned);
  if (code === null) return null;
  const nationalNumber = digits.slice(code.length);
  const list = numbering.countriesOf(code);
  const country = list.length === 1 ? (list[0] ?? null) : surelyCountry({ fits: numbering.fits(code, nationalNumber) });
  return {
    country,
    callingCode: code,
    ...showNumber(numbering, code, nationalNumber, country),
    needsData: numbering.dataOf(code) === undefined ? code : null,
  };
}
