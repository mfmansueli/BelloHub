// One edit of the field: the text, the caret and the country after it. The caret is counted in digits, so separators
// come and go without moving it, and no digit is ever dropped.
import { AsYouType, type CountryCode as LibraryCountry, type MetadataJson } from 'libphonenumber-js/core';

import { clean, MAX_INPUT, plainCharacter } from './clean';
import { showNumber } from './format';
import { surelyCountry, type Numbering, type Reading } from './numbering';
import { parse, readInternational, readNational } from './parse';
import type { CodeData, EditAction, EditInput, EditResult } from './types';

interface Draft {
  readonly text: string;
  readonly caret: number;
}

interface Control {
  readonly country: string | null;
  readonly chosen: boolean;
}

const significant = (character: string): boolean => /^[0-9+]$/.test(plainCharacter(character));
const separator = (character: string): boolean => /^[ ()./-]?$/.test(plainCharacter(character));
const countSignificant = (text: string): number => Array.from(text).filter(significant).length;

const within = (value: unknown, length: number): number => {
  const whole = typeof value === 'number' && Number.isFinite(value) ? Math.trunc(value) : length;
  return Math.min(Math.max(whole, 0), length);
};

// MARK: The raw text after the key

function previousCharacter(
  text: string,
  position: number,
): { readonly character: string; readonly start: number } | null {
  if (position <= 0) return null;
  // Two units for an emoji, one for the rest, and never a walk over the whole text: a paste can be very long.
  const pair = position > 1 && (text.codePointAt(position - 2) ?? 0) > 0xffff;
  const start = position - (pair ? 2 : 1);
  return { character: text.slice(start, position), start };
}

/** Backspace with no selection: the digit before the caret, however many separators are in between. */
function removeBefore(text: string, caret: number): Draft {
  let position = caret;
  for (;;) {
    const found = previousCharacter(text, position);
    if (found === null) break;
    if (!separator(found.character))
      return { text: text.slice(0, found.start) + text.slice(position), caret: found.start };
    position = found.start;
  }
  // Only separators before the caret. When nothing else is in the field, the key clears them; else it has nothing to
  // do.
  return Array.from(text).every(separator) ? { text: text.slice(caret), caret: 0 } : { text, caret };
}

function removeAfter(text: string, caret: number): Draft {
  let position = caret;
  for (const character of text.slice(caret)) {
    if (!separator(character))
      return { text: text.slice(0, position) + text.slice(position + character.length), caret: position };
    position += character.length;
  }
  return Array.from(text).every(separator) ? { text: text.slice(0, caret), caret } : { text, caret };
}

function applyKey(input: EditInput): Draft {
  const { text, replacement } = input;
  if (input.action === 'replaceAll') return { text: replacement, caret: within(input.end, replacement.length) };
  const first = within(input.start, text.length);
  const last = within(input.end, text.length);
  const start = Math.min(first, last);
  const end = Math.max(first, last);
  const removed = text.slice(start, end);
  // A selection of separators only would be put back by the mask and trap the key, so it counts as a caret.
  const nothingSelected = removed === '' || Array.from(removed).every(separator);
  if (input.action === 'backspace' && nothingSelected) return removeBefore(text, end);
  if (input.action === 'deleteForward' && nothingSelected) return removeAfter(text, start);
  const inserted =
    input.action === 'insert' || input.action === 'paste' || input.action === 'autofill' ? replacement : '';
  return { text: text.slice(0, start) + inserted + text.slice(end), caret: start + inserted.length };
}

// MARK: The mask

/** The library's mask, only when it shows exactly the digits it was given. */
function mask(data: CodeData, country: string | null, typed: string): string {
  const shown = new AsYouType(
    (country ?? undefined) as LibraryCountry | undefined,
    data as unknown as MetadataJson,
  ).input(typed);
  return shown.replace(/[^0-9+]/g, '') === typed ? shown : typed;
}

function maskNational(data: CodeData, code: string, country: string, digits: string): string {
  const shown = mask(data, country, digits);
  if (shown !== digits || digits.length < 4) return shown;
  // Some countries have no group for a number typed without its trunk zero: 612345678 is shown as in +33 6 12 34 56 78.
  const prefix = `+${code} `;
  const abroad = mask(data, null, `+${code}${digits}`);
  return abroad.startsWith(prefix) ? abroad.slice(prefix.length) : shown;
}

/** Where the caret goes: right after as many digits as it had before it. */
function caretAfter(text: string, count: number): number {
  if (count === 0) return 0;
  let seen = 0;
  for (let position = 0; position < text.length; position += 1) {
    if (!/[0-9+]/.test(text[position] ?? '')) continue;
    seen += 1;
    if (seen === count) return position + 1;
  }
  return text.length;
}

// MARK: The edit

const COMPLETES: ReadonlySet<EditAction> = new Set(['paste', 'autofill', 'replaceAll']);

export function edit(numbering: Numbering, input: EditInput): EditResult {
  const control: Control =
    numbering.codeOfCountry(input.country) === null
      ? { country: null, chosen: false }
      : { country: input.country, chosen: input.chosen };
  // A shared code can leave the control with no country. With no plus in the field any more, that code is gone: the
  // suggestion is back, so an empty field always has a country.
  const suggested = numbering.codeOfCountry(input.suggested) === null ? null : (input.suggested ?? null);
  const withoutPlus: Control = control.country === null ? { country: suggested, chosen: false } : control;
  const draft = applyKey(input);
  const cleaned = clean(draft.text);
  if (!cleaned.ok) {
    if (cleaned.reason === 'empty') return result(numbering, withoutPlus, { text: '', caret: 0 }, null);
    if (cleaned.reason === 'incomplete' && countSignificant(draft.text) === 1)
      return result(numbering, control, { text: '+', caret: draft.caret > 0 ? 1 : 0 }, '');
    // A text the engine does not read stays as it is: dropping a part would make another number.
    const own = internationalDigits(draft.text);
    return result(numbering, own === null ? withoutPlus : control, draft, own);
  }
  const { digits } = cleaned;
  if (cleaned.international) return editInternational(numbering, input.action, control, draft, digits);
  return editNational(numbering, input.action, withoutPlus, draft, digits);
}

/** The digits after a leading plus in a text that could not be read, so the control can still show its code. */
function internationalDigits(text: string): string | null {
  const plain = Array.from(text.slice(0, MAX_INPUT), plainCharacter).join('').trim().replace(/^tel:/i, '');
  return /^\(*\+/.test(plain) ? (/[0-9]+/.exec(plain)?.[0] ?? '') : null;
}

function editNational(
  numbering: Numbering,
  action: EditAction,
  control: Control,
  draft: Draft,
  digits: string,
): EditResult {
  const { country } = control;
  const code = numbering.codeOfCountry(country);
  // No country, no mask: the text stays as typed.
  if (country === null || code === null) return result(numbering, control, draft, null);
  const data = numbering.dataOf(code);
  if (data === undefined) return result(numbering, control, draft, null, code);
  if ((action === 'paste' || action === 'autofill') && digits.startsWith(code)) {
    // "5511..." from a paste or autofill: the code is already in the control, so it is not shown twice.
    const read = parse(numbering, digits, country, 'business');
    if (read.ok && read.e164 === `+${digits}` && roundTrips(numbering, read.national, country, read.e164))
      return collapsed(numbering, draft, read.national, country);
  }
  const { reading, international } = readNational(numbering, digits, country, code);
  // The control shows the country of the number that will be saved: 0033 6 ... in a Portuguese field is French.
  if (international !== null && reading.ok && reading.code !== code)
    return editInternational(numbering, action, control, withPlus(draft, digits, international), international);
  const missing = !reading.ok && reading.reason === 'needsData' ? reading.code : null;
  return masked(numbering, control, draft, maskNational(data, code, country, digits), null, missing);
}

/** The draft with a plus in place of its international prefix. The caret keeps the digits it had on its left. */
function withPlus(draft: Draft, digits: string, international: string): Draft {
  const before = countSignificant(draft.text.slice(0, draft.caret));
  const prefix = digits.length - international.length;
  return { text: `+${international}`, caret: before === 0 ? 0 : 1 + Math.max(before - prefix, 0) };
}

function editInternational(
  numbering: Numbering,
  action: EditAction,
  control: Control,
  draft: Draft,
  digits: string,
): EditResult {
  const split = numbering.split(digits);
  // An unfinished or unknown code changes nothing in the control: no flicker.
  if (split.state !== 'code') return masked(numbering, control, draft, `+${digits}`, digits);
  const data = numbering.dataOf(split.code);
  const reading = readInternational(numbering, digits, control.country);
  const next = numbering.isNonGeographic(split.code) ? control : controlFor(numbering, split.code, reading, control);
  if (data === undefined) return masked(numbering, next, draft, `+${digits}`, digits, split.code);
  if (COMPLETES.has(action) && reading.ok && next.country !== null) {
    // A complete number: its code moves to the control, if the national text means the same number there.
    const { national } = showNumber(numbering, reading.code, reading.nationalNumber, next.country);
    if (roundTrips(numbering, national, next.country, reading.e164))
      return collapsed(numbering, draft, national, next.country);
  }
  return masked(numbering, next, draft, mask(data, null, `+${digits}`), digits);
}

/** Decision G: a typed code changes the country only when the code has one country, or the number surely is of one. */
function controlFor(numbering: Numbering, code: string, reading: Reading, control: Control): Control {
  const list = numbering.countriesOf(code);
  const sure = list.length === 1 ? (list[0] ?? null) : reading.ok ? surelyCountry(reading) : null;
  const fitsCode = control.country !== null && list.includes(control.country);
  if (fitsCode && (control.chosen || sure === null || sure === control.country)) return control;
  return { country: sure, chosen: sure !== null };
}

function roundTrips(numbering: Numbering, national: string, country: string, e164: string): boolean {
  const read = parse(numbering, national, country, 'business');
  return read.ok && read.e164 === e164;
}

// MARK: The answer

/** The number is complete, so its country counts as chosen: a later suggestion must not read it in another country. */
function collapsed(numbering: Numbering, draft: Draft, national: string, country: string): EditResult {
  const after = countSignificant(draft.text.slice(draft.caret));
  const total = countSignificant(national);
  const caret = after === 0 ? national.length : caretAfter(national, Math.max(total - after, 0));
  return result(numbering, { country, chosen: true }, { text: national, caret }, null);
}

function masked(
  numbering: Numbering,
  control: Control,
  draft: Draft,
  text: string,
  international: string | null,
  needsData: string | null = null,
): EditResult {
  const after = countSignificant(draft.text.slice(draft.caret));
  const caret = after === 0 ? text.length : caretAfter(text, countSignificant(draft.text.slice(0, draft.caret)));
  return result(numbering, control, { text, caret }, international, needsData);
}

function result(
  numbering: Numbering,
  control: Control,
  draft: Draft,
  international: string | null,
  needsData: string | null = null,
): EditResult {
  const split = international === null ? null : numbering.split(international);
  const callingCode =
    split === null ? numbering.codeOfCountry(control.country) : split.state === 'code' ? split.code : null;
  const low = draft.text.charCodeAt(draft.caret);
  // Never inside a pair of units.
  const caret = low >= 0xdc00 && low <= 0xdfff && draft.caret > 0 ? draft.caret - 1 : draft.caret;
  return {
    text: draft.text,
    start: caret,
    end: caret,
    country: control.country,
    chosen: control.chosen,
    isInternational: international !== null,
    callingCode,
    needsData,
  };
}
