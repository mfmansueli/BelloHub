// Reads the whole text or refuses it. Nothing is ever filtered away to make a number out of what is left.
import type { Reason } from './types';

export const MAX_INPUT = 64;

export type Clean =
  | { readonly ok: true; readonly international: boolean; readonly digits: string }
  | { readonly ok: false; readonly reason: Reason };

const refuse = (reason: Reason): Clean => ({ ok: false, reason });

/** The first digit of every script the app accepts: Arabic-Indic, Persian, Devanagari, fullwidth. */
const ZEROS = [0x660, 0x6f0, 0x966, 0xff10];

// Marks with no width and no meaning in a number: zero width, direction, soft hyphen, word joiner, byte order.
const HIDDEN = /[\u{AD}\u{61C}\u{180E}\u{200B}-\u{200F}\u{202A}-\u{202E}\u{2060}\u{2066}-\u{2069}\u{FEFF}]/u;
const SPACE = /[\u{A0}\u{1680}\u{2000}-\u{200A}\u{202F}\u{205F}\u{3000}]/u;
const HYPHEN = /[\u{2010}-\u{2015}\u{2212}\u{30FC}\u{FF0D}]/u;

/** One character as the number means it: a digit, plus or separator; '' for a hidden mark; itself when unknown. */
export function plainCharacter(character: string): string {
  if (character >= ' ' && character <= '~') return character;
  const point = character.codePointAt(0) ?? 0;
  const zero = ZEROS.find((first) => point >= first && point < first + 10);
  if (zero !== undefined) return String(point - zero);
  if (HIDDEN.test(character)) return '';
  if (SPACE.test(character)) return ' ';
  if (HYPHEN.test(character)) return '-';
  switch (point) {
    case 0xff0b:
      return '+';
    case 0xff08:
      return '(';
    case 0xff09:
      return ')';
    case 0xff0e:
      return '.';
    case 0xff0f:
      return '/';
    default:
      return character;
  }
}

/** Words that announce an extension. They only choose the error: any letter is refused. */
const EXTENSION_WORDS = new Set(
  (
    'x ext extn extension extensión extensão extensao ramal ramais anexo anexos int interno interna inter ' +
    'poste pst durchwahl dw nebenstelle app apparat ' +
    'dahili pesawat pes toestel tst доб добавочный एक्सटेंशन विस्तार एक्स تحويلة داخلي 内線 分机'
  ).split(' '),
);

/** Number, one extension word, perhaps its digits: "3123-4567 ramal 9". */
function announcesExtension(text: string): boolean {
  const match = /^([^\p{L}\p{M}]*)([\p{L}\p{M}]+)[\s.:]*\d*[\s)]*$/u.exec(text.normalize('NFC'));
  // Turkish İ becomes i plus a dot above in lower case.
  return (
    match !== null &&
    /\d/.test(match[1] ?? '') &&
    EXTENSION_WORDS.has((match[2] ?? '').toLowerCase().replace(/\u{307}/gu, ''))
  );
}

const countDigits = (text: string): number => text.replace(/\D/g, '').length;

/**
 * Digits in brackets are an area code or a trunk zero: "(11) 3123-4567", "+44 (0) 20 ...". After the number itself they
 * are its extension or a second number. Where lengths vary (Germany, Italy) the joined digits are a valid number too, so
 * the place decides: late in the text, or with no rest of a number behind them.
 */
function lateBracket(text: string): Reason | null {
  // 00 + a code of three digits + an area of two: "00351 21 (0) ..." is the longest real beginning.
  const beginning = text.startsWith('00') ? 7 : 6;
  for (const match of text.matchAll(/\(([^()]*)/g)) {
    const inside = countDigits(match[1] ?? '');
    if (inside === 0) continue;
    const before = countDigits(text.slice(0, match.index));
    const after = countDigits(text.slice(match.index + match[0].length));
    if (before > beginning || (before >= 5 && after < 4)) return inside >= 7 ? 'multipleNumbers' : 'extension';
  }
  return null;
}

/** A globally qualified tel: link, and nothing else: "tel:+33-6-12-34-56-78". */
function cleanLink(text: string): Clean {
  const digits = /^tel:\+([0-9().-]+)$/i.exec(text)?.[1]?.replace(/\D/g, '');
  if (digits !== undefined && digits !== '') return { ok: true, international: true, digits };
  return refuse(/;\s*(ext|isub)=|,/i.test(text) ? 'extension' : 'unsupportedText');
}

export function clean(input: string): Clean {
  if (input.length > MAX_INPUT) return refuse('inputTooLong');
  const text = Array.from(input, plainCharacter).join('').trim();
  if (text === '') return refuse('empty');
  if (/^tel:/i.test(text)) return cleanLink(text);
  if (announcesExtension(text)) return refuse('extension');
  if (!/^[0-9+ ()./,;#*\s-]+$/.test(text)) return refuse('unsupportedText');

  const international = /^\(*\+/.test(text);
  const firstPlus = text.indexOf('+');
  if (firstPlus >= 0 && !international) return refuse('unsupportedText');
  const secondPlus = text.indexOf('+', firstPlus + 1);
  if (firstPlus >= 0 && secondPlus >= 0)
    return refuse(countDigits(text.slice(firstPlus, secondPlus)) >= 7 ? 'multipleNumbers' : 'multiplePlus');

  const pause = text.search(/[,;#*]/);
  if (pause >= 0) {
    if (countDigits(text.slice(0, pause)) === 0) return refuse('unsupportedText');
    return refuse(countDigits(text.slice(pause)) >= 7 ? 'multipleNumbers' : 'extension');
  }
  if (/[^\S ]/.test(text)) return refuse('multipleNumbers');
  const bracket = lateBracket(text);
  if (bracket !== null) return refuse(bracket);

  // "030/123456" is an area code. Later than that, or twice, a slash means a second number.
  const slash = text.indexOf('/');
  if (slash >= 0 && (text.indexOf('/', slash + 1) >= 0 || countDigits(text.slice(0, slash)) > 5))
    return refuse('multipleNumbers');
  // A long part with its own trunk zero is a whole number, so what comes before the slash is not its area code. Seven
  // digits can still be the rest of an Italian mobile: "333/0123456".
  if (slash >= 0 && /^\D*0/.test(text.slice(slash + 1)) && countDigits(text.slice(slash + 1)) >= 8)
    return refuse('multipleNumbers');

  const digits = text.replace(/\D/g, '');
  return digits === '' ? refuse('incomplete') : { ok: true, international, digits };
}
