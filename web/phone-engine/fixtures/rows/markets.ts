// The 24 markets and the sibling countries of section 6, built on Google's own example numbers (metadata 9.0.44):
// mobile and fixed, in every way to write them, one digit short and one digit too many.
import type { ParseCase } from '../types';
import { accepts, refuses } from './make';

type Row = readonly [
  region: string,
  line: 'mobile' | 'fixed',
  e164: string,
  numberKind: string,
  national: string,
  international: string,
  /** What one digit less is, when that is still a number of the country (variable lengths). */
  oneLess: string | null,
  /** The same for one more digit (a zero at the end). */
  oneMore: string | null,
];

const MARKETS: readonly Row[] = [
  ['BR', 'mobile', '+5511961234567', 'mobile', '(11) 96123-4567', '+55 11 96123 4567', null, null],
  ['BR', 'fixed', '+551123456789', 'fixed', '(11) 2345-6789', '+55 11 2345 6789', null, null],
  ['PT', 'mobile', '+351912345678', 'mobile', '912 345 678', '+351 912 345 678', null, null],
  ['PT', 'fixed', '+351212345678', 'fixed', '21 234 5678', '+351 21 234 5678', null, null],
  ['ES', 'mobile', '+34612345678', 'mobile', '612 34 56 78', '+34 612 34 56 78', null, null],
  ['ES', 'fixed', '+34810123456', 'fixed', '810 12 34 56', '+34 810 12 34 56', null, null],
  ['MX', 'mobile', '+522221234567', 'fixedOrMobile', '222 123 4567', '+52 222 123 4567', null, null],
  ['MX', 'fixed', '+522001234567', 'fixed', '200 123 4567', '+52 200 123 4567', null, null],
  ['US', 'mobile', '+12015550123', 'fixedOrMobile', '(201) 555-0123', '+1 201 555 0123', null, null],
  ['US', 'fixed', '+12015550123', 'fixedOrMobile', '(201) 555-0123', '+1 201 555 0123', null, null],
  ['AR', 'mobile', '+5491123456789', 'mobile', '011 15-2345-6789', '+54 9 11 2345 6789', null, null],
  ['AR', 'fixed', '+541123456789', 'fixed', '011 2345-6789', '+54 11 2345 6789', null, null],
  ['CO', 'mobile', '+573211234567', 'mobile', '321 1234567', '+57 321 1234567', null, null],
  ['CO', 'fixed', '+576012345678', 'fixed', '(601) 2345678', '+57 601 2345678', null, null],
  ['CL', 'mobile', '+56221234567', 'fixedOrMobile', '(2) 2123 4567', '+56 2 2123 4567', null, null],
  ['CL', 'fixed', '+56600123456', 'fixed', '600 123 456', '+56 600 123 456', null, null],
  ['PE', 'mobile', '+51912345678', 'mobile', '912 345 678', '+51 912 345 678', null, null],
  ['PE', 'fixed', '+5111234567', 'fixed', '(01) 1234567', '+51 1 1234567', null, null],
  ['IT', 'mobile', '+393123456789', 'mobile', '312 345 6789', '+39 312 345 6789', null, null],
  ['IT', 'fixed', '+390212345678', 'fixed', '02 1234 5678', '+39 02 1234 5678', '+39021234567', '+3902123456780'],
  ['FR', 'mobile', '+33612345678', 'mobile', '06 12 34 56 78', '+33 6 12 34 56 78', null, null],
  ['FR', 'fixed', '+33123456789', 'fixed', '01 23 45 67 89', '+33 1 23 45 67 89', null, null],
  ['DE', 'mobile', '+4915123456789', 'mobile', '01512 3456789', '+49 1512 3456789', null, null],
  ['DE', 'fixed', '+4930123456', 'fixed', '030 123456', '+49 30 123456', '+493012345', '+49301234560'],
  ['AT', 'mobile', '+43664123456', 'mobile', '0664 123456', '+43 664 123456', '+4366412345', '+436641234560'],
  ['AT', 'fixed', '+431234567890', 'fixed', '01 234567890', '+43 1 234567890', '+43123456789', '+4312345678900'],
  ['CH', 'mobile', '+41781234567', 'mobile', '078 123 45 67', '+41 78 123 45 67', null, null],
  ['CH', 'fixed', '+41212345678', 'fixed', '021 234 56 78', '+41 21 234 56 78', null, null],
  ['GB', 'mobile', '+447400123456', 'mobile', '07400 123456', '+44 7400 123456', null, null],
  ['GB', 'fixed', '+441212345678', 'fixed', '0121 234 5678', '+44 121 234 5678', null, null],
  ['IE', 'mobile', '+353850123456', 'mobile', '085 012 3456', '+353 85 012 3456', null, null],
  ['IE', 'fixed', '+3532212345', 'fixed', '(022) 12345', '+353 22 12345', null, null],
  ['AU', 'mobile', '+61412345678', 'mobile', '0412 345 678', '+61 412 345 678', null, null],
  ['AU', 'fixed', '+61212345678', 'fixed', '(02) 1234 5678', '+61 2 1234 5678', null, null],
  ['NZ', 'mobile', '+64211234567', 'mobile', '021 123 4567', '+64 21 123 4567', '+6421123456', '+642112345670'],
  ['NZ', 'fixed', '+6432345678', 'fixed', '03 234 5678', '+64 3 234 5678', null, null],
  ['ZA', 'mobile', '+27711234567', 'mobile', '071 123 4567', '+27 71 123 4567', null, null],
  ['ZA', 'fixed', '+27101234567', 'fixed', '010 123 4567', '+27 10 123 4567', null, null],
  ['IN', 'mobile', '+918123456789', 'mobile', '081234 56789', '+91 81234 56789', null, null],
  ['IN', 'fixed', '+917410410123', 'fixedOrMobile', '074104 10123', '+91 74104 10123', null, null],
  ['TR', 'mobile', '+905012345678', 'mobile', '0501 234 56 78', '+90 501 234 56 78', null, null],
  ['TR', 'fixed', '+902123456789', 'fixed', '(0212) 345 67 89', '+90 212 345 67 89', null, null],
  ['ID', 'mobile', '+62812345678', 'mobile', '0812-345-678', '+62 812 345 678', null, '+628123456780'],
  ['ID', 'fixed', '+62218350123', 'fixed', '(021) 8350123', '+62 21 8350123', null, '+622183501230'],
  ['SA', 'mobile', '+966512345678', 'mobile', '051 234 5678', '+966 51 234 5678', null, null],
  ['SA', 'fixed', '+966112345678', 'fixed', '011 234 5678', '+966 11 234 5678', null, null],
  ['AE', 'mobile', '+971501234567', 'mobile', '050 123 4567', '+971 50 123 4567', null, null],
  ['AE', 'fixed', '+97122345678', 'fixed', '02 234 5678', '+971 2 234 5678', null, null],
  ['CA', 'mobile', '+15062345678', 'fixedOrMobile', '(506) 234-5678', '+1 506 234 5678', null, null],
  ['CA', 'fixed', '+15062345678', 'fixedOrMobile', '(506) 234-5678', '+1 506 234 5678', null, null],
  ['JP', 'mobile', '+819012345678', 'mobile', '090-1234-5678', '+81 90 1234 5678', null, null],
  ['JP', 'fixed', '+81312345678', 'fixed', '03-1234-5678', '+81 3 1234 5678', null, null],
  ['FI', 'mobile', '+358412345678', 'mobile', '041 2345678', '+358 41 2345678', '+35841234567', '+3584123456780'],
  ['FI', 'fixed', '+358131234567', 'fixed', '013 1234567', '+358 13 1234567', '+35813123456', null],
  ['NL', 'mobile', '+31612345678', 'mobile', '06 12345678', '+31 6 12345678', null, null],
  ['NL', 'fixed', '+31101234567', 'fixed', '010 123 4567', '+31 10 123 4567', null, null],
  ['KZ', 'mobile', '+77710009998', 'mobile', '8 (771) 000 9998', '+7 771 000 9998', null, null],
  ['KZ', 'fixed', '+77123456789', 'fixed', '8 (71234) 5 67 89', '+7 71234 5 67 89', null, null],
  ['RU', 'mobile', '+79123456789', 'mobile', '8 (912) 345-67-89', '+7 912 345 67 89', null, null],
  ['RU', 'fixed', '+73011234567', 'fixed', '8 (301) 123-45-67', '+7 301 123 45 67', null, null],
  ['GG', 'mobile', '+447781123456', 'mobile', '07781 123456', '+44 7781 123456', null, null],
  ['GG', 'fixed', '+441481256789', 'fixed', '01481 256789', '+44 1481 256789', null, null],
  ['JE', 'mobile', '+447797712345', 'mobile', '07797 712345', '+44 7797 712345', null, null],
  ['JE', 'fixed', '+441534456789', 'fixed', '01534 456789', '+44 1534 456789', null, null],
  ['IM', 'mobile', '+447924123456', 'mobile', '07924 123456', '+44 7924 123456', null, null],
  ['IM', 'fixed', '+441624756789', 'fixed', '01624 756789', '+44 1624 756789', null, null],
  ['PR', 'mobile', '+17872345678', 'fixedOrMobile', '(787) 234-5678', '+1 787 234 5678', null, null],
  ['PR', 'fixed', '+17872345678', 'fixedOrMobile', '(787) 234-5678', '+1 787 234 5678', null, null],
  ['VA', 'mobile', '+393123456789', 'mobile', '312 345 6789', '+39 312 345 6789', null, null],
  ['VA', 'fixed', '+390669812345', 'fixed', '06 6981 2345', '+39 06 6981 2345', '+39066981234', '+3906698123450'],
];

// A number of these shared codes does not name one country, so only the chosen one can be shown.
const COUNTRY_NOT_SURE = new Set(['AU-mobile', 'FI-mobile', 'IT-mobile', 'IM-mobile', 'VA-mobile', 'FI-fixed']);

function rows([region, line, e164, numberKind, national, international, oneLess, oneMore]: Row): ParseCase[] {
  const id = `${region}-${line}`;
  const abroad = region === 'BR' ? 'FR' : 'BR';
  const sure = COUNTRY_NOT_SURE.has(id) ? {} : { country: region };
  const boundary = (name: string, input: string, expected: string | null): ParseCase => (expected === null ? refuses(`${id}-${name}`, 'plan', input, region) : accepts(`${id}-${name}`, 'plan', input, region, expected));
  return [
    accepts(`${id}-e164`, 'plan', e164, abroad, e164, { ...sure, numberKind, international }),
    accepts(`${id}-international`, 'plan', international, region, e164, { country: region, numberKind, national, international }),
    accepts(`${id}-national`, 'plan', national, region, e164, { country: region, numberKind, national }),
    accepts(`${id}-no-country`, 'plan', international, null, e164, sure),
    boundary('one-less', e164.slice(0, -1), oneLess),
    boundary('one-more', `${e164}0`, oneMore),
  ];
}

export const marketRows: readonly ParseCase[] = MARKETS.flatMap(rows);
