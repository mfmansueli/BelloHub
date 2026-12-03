// Decision E (D155): 00 and its relatives count as + only where the chosen country's own international prefix is that
// one; everything else, and every text with two valid readings, asks for + and the country code.
import type { ParseCase } from '../types';
import { accepts, refuses } from './make';

const FR = '+33612345678';

export const BRAZILIAN_AREA_CODES = [
  11, 12, 13, 14, 15, 16, 17, 18, 19, 21, 22, 24, 27, 28, 31, 32, 33, 34, 35, 37, 38, 41, 42, 43, 44, 45, 46, 47, 48, 49, 51, 53, 54, 55,
  61, 62, 63, 64, 65, 66, 67, 68, 69, 71, 73, 74, 75, 77, 79, 81, 82, 83, 84, 85, 86, 87, 88, 89, 91, 92, 93, 94, 95, 96, 97, 98, 99,
];

// P3.17: 00 + an area code + a Brazilian line, one zero too many. Never a foreign number.
const afterZeros: ParseCase[] = BRAZILIAN_AREA_CODES.flatMap((area) => [
  refuses(`br-00-${area}-mobile`, 'identity', `00${area}987654321`, 'BR'),
  refuses(`br-00-${area}-mobile-mask`, 'identity', `00 (${area}) 91234-5678`, 'BR'),
  refuses(`br-00-${area}-fixed`, 'identity', `00${area}31234567`, 'BR'),
  refuses(`br-00-${area}-fixed-mask`, 'identity', `00 (${area}) 3344-5566`, 'BR'),
]);

const international: ParseCase[] = [
  accepts('br-0055', 'identity', '0055 11 91234-5678', 'BR', '+5511912345678'),
  accepts('br-0055-fixed', 'identity', '0055 11 3123-4567', 'BR', '+551131234567'),
  refuses('br-0055-two-readings', 'identity', '0055 33 98765-4321', 'BR', 'ambiguousPrefix'),
  refuses('br-00-fr', 'identity', '0033 6 12 34 56 78', 'BR', 'ambiguousPrefix'),
  refuses('br-00-carrier-fr', 'identity', '00 15 33 6 12 34 56 78', 'BR', 'ambiguousPrefix'),
  refuses('br-00-carrier-21', 'identity', '0021 1 201 555 0123', 'BR', 'ambiguousPrefix'),
  refuses('br-00-georgia', 'identity', '00995322123456', 'BR', 'ambiguousPrefix'),
  refuses('br-011', 'identity', '011 33 6 12 34 56 78', 'BR'),
  accepts('fr-00', 'identity', '0033 6 12 34 56 78', 'FR', FR),
  accepts('pt-00', 'identity', '0033 6 12 34 56 78', 'PT', FR, { country: 'FR' }),
  accepts('de-00', 'identity', '0049 30 123456', 'DE', '+4930123456'),
  accepts('gb-00-fr', 'identity', '00 33 6 12 34 56 78', 'GB', FR),
  accepts('ar-00', 'identity', '00 55 11 91234-5678', 'AR', '+5511912345678'),
  accepts('cl-00', 'identity', '00 55 11 91234-5678', 'CL', '+5511912345678'),
  accepts('mx-00', 'identity', '00 55 11 91234-5678', 'MX', '+5511912345678'),
  refuses('mx-09', 'identity', '09 55 11 91234-5678', 'MX', 'ambiguousPrefix'),
  refuses('co-00', 'identity', '00 55 11 91234-5678', 'CO', 'ambiguousPrefix'),
  refuses('co-00-carrier', 'identity', '009 55 11 91234-5678', 'CO', 'ambiguousPrefix'),
  refuses('id-008', 'identity', '008 33 6 12 34 56 78', 'ID', 'ambiguousPrefix'),
  refuses('us-00', 'identity', '0033 6 12 34 56 78', 'US', 'ambiguousPrefix'),
  accepts('us-011', 'identity', '011 33 6 12 34 56 78', 'US', FR, { country: 'FR' }),
  accepts('ca-011', 'identity', '01133612345678', 'CA', FR),
  accepts('au-0011', 'identity', '0011 33 6 12 34 56 78', 'AU', FR),
  refuses('au-00', 'identity', '0033 6 12 34 56 78', 'AU', 'ambiguousPrefix'),
  refuses('gb-0011', 'identity', '0011 33 6 12 34 56 78', 'GB'),
  accepts('jp-010', 'identity', '010 33 6 12 34 56 78', 'JP', FR),
  refuses('jp-00', 'identity', '0033 6 12 34 56 78', 'JP'),
  accepts('ru-810', 'identity', '810 33 6 12 34 56 78', 'RU', FR),
  refuses('fr-00-unknown-code', 'identity', '00999 12345678', 'FR', 'unknownCallingCode'),
  refuses('fr-000', 'identity', '00033612345678', 'FR'),
  refuses('fr-00-unfinished', 'identity', '0033 6 12', 'FR', 'incomplete'),
  refuses('fr-00-non-geographic', 'identity', '00800 12345678', 'FR', 'nonGeographic'),
];

// Own code with no plus: only when the national reading is not possible (P5.5b).
const ownCode: ParseCase[] = [
  accepts('own-br', 'identity', '55 11 96123-4567', 'BR', '+5511961234567'),
  accepts('own-br-fixed', 'identity', '55 11 2345-6789', 'BR', '+551123456789'),
  accepts('area-55', 'identity', '55 99123-4567', 'BR', '+5555991234567'),
  accepts('area-55-fixed', 'identity', '55 3221-1234', 'BR', '+555532211234'),
  accepts('own-gb', 'identity', '44 7400 123456', 'GB', '+447400123456'),
  accepts('own-de-fixed', 'identity', '49 30 123456', 'DE', '+4930123456'),
  refuses('own-de-two-readings', 'identity', '49 1512 3456789', 'DE', 'ambiguousPrefix'),
  accepts('own-at', 'identity', '43 1 234567', 'AT', '+431234567'),
  accepts('own-it', 'identity', '39 02 1234 5678', 'IT', '+390212345678'),
  accepts('own-it-mobile', 'identity', '39 312 345 6789', 'IT', '+393123456789'),
  accepts('own-us', 'identity', '1 201 555 0123', 'US', '+12015550123'),
  refuses('foreign-code-no-plus', 'identity', '33 6 12 34 56 78', 'BR'),
];

// Trunk and carrier prefixes come from the metadata.
const trunk: ParseCase[] = [
  accepts('br-trunk', 'identity', '0 11 96123-4567', 'BR', '+5511961234567'),
  accepts('br-carrier-15', 'identity', '0 15 11 96123-4567', 'BR', '+5511961234567'),
  accepts('br-carrier-21-fixed', 'identity', '0 21 11 2345-6789', 'BR', '+551123456789'),
  accepts('br-collect-90', 'identity', '90 15 11 96123-4567', 'BR', '+5511961234567'),
  accepts('gb-trunk-after-code', 'identity', '+44 (0)7400 123456', 'GB', '+447400123456'),
  accepts('gb-trunk-after-code-abroad', 'identity', '+44 07400 123456', 'BR', '+447400123456'),
  accepts('ar-9', 'identity', '9 11 2345-6789', 'AR', '+5491123456789'),
  accepts('ar-11-15', 'identity', '11 15-2345-6789', 'AR', '+5491123456789'),
  accepts('ar-011-15', 'identity', '011 15-2345-6789', 'AR', '+5491123456789'),
  accepts('ar-011-fixed', 'identity', '011 2345-6789', 'AR', '+541123456789', { numberKind: 'fixed' }),
  accepts('ar-11-fixed', 'identity', '11 2345-6789', 'AR', '+541123456789', { numberKind: 'fixed' }),
  accepts('ch-trunk', 'plan', '044 668 18 00', 'CH', '+41446681800'),
  accepts('us-no-trunk', 'identity', '(415) 555-2671', 'US', '+14155552671'),
  accepts('ca-intl', 'identity', '+1 416 555 0123', 'CA', '+14165550123', { country: 'CA' }),
  accepts('mx-ten', 'plan', '222 123 4567', 'MX', '+522221234567'),
  refuses('mx-old-1', 'plan', '+52 1 222 123 4567', 'MX'),
  refuses('mx-old-044', 'plan', '044 222 123 4567', 'MX'),
  refuses('mx-old-045', 'plan', '045 222 123 4567', 'MX'),
  refuses('mx-old-01', 'plan', '01 222 123 4567', 'MX'),
];

export const prefixRows: readonly ParseCase[] = [...afterZeros, ...international, ...ownCode, ...trunk];
