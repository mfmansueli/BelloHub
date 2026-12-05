// Numbering plans: short lines, hand rules, kinds of number, emergency and short codes, shared codes.
import type { ParseCase } from '../types';
import { accepts, refuses } from './make';

const short: ParseCase[] = [
  accepts('at-seven', 'plan', '+4312345', 'AT', '+4312345', { numberKind: 'fixed' }),
  accepts('at-seven-national', 'plan', '01 2345', 'AT', '+4312345'),
  accepts('de-seven', 'plan', '+4930123', 'DE', '+4930123', { numberKind: 'fixed' }),
  accepts('lu-seven', 'plan', '+3522712', 'LU', '+3522712'),
  accepts('nu-seven', 'plan', '+6837012', 'NU', '+6837012'),
  accepts('ta-seven', 'plan', '+2908999', 'TA', '+2908999'),
  accepts('tk-seven', 'plan', '+6907290', 'TK', '+6907290'),
  // Decision C: the ten Austrian lines with 6 digits in all are refused with a clear error.
  ...Array.from({ length: 10 }, (_, digit) => refuses(`at-six-${digit}`, 'plan', `+43111${digit}`, 'AT', 'tooShort')),
  refuses('at-six-national', 'plan', '01 110', 'AT', 'tooShort'),
  refuses('pe-no-area', 'plan', '1234567', 'PE'),
  accepts('it-long', 'plan', '+39 06 6982 1234', 'IT', '+390669821234'),
];

// A South African mobile has 9 digits; the metadata also allows 5 to 8 (decision F, hand rule).
const southAfrica: ParseCase[] = [
  accepts('za-nine', 'plan', '081 123 4567', 'ZA', '+27811234567', { numberKind: 'mobile' }),
  refuses('za-five', 'plan', '+27 81123', 'ZA'),
  refuses('za-six', 'plan', '+27 811234', 'ZA'),
  refuses('za-seven', 'plan', '+27 8112345', 'ZA'),
  refuses('za-eight', 'plan', '+27 81123456', 'ZA'),
  accepts('za-fixed', 'plan', '010 123 4567', 'ZA', '+27101234567', { numberKind: 'fixed' }),
];

// Colombia: every line has 10 digits since 2021 (CRC 5826 of 2019); 46xxxxxx is the old form of 604 6xxxxxx.
const colombia: ParseCase[] = [
  refuses('co-seven', 'plan', '1 234 5678', 'CO'),
  refuses('co-eight', 'plan', '+57 4612 3456', 'CO'),
  refuses('co-eight-national', 'plan', '4612 3456', 'CO'),
  accepts('co-ten', 'plan', '604 6123456', 'CO', '+576046123456', { numberKind: 'fixed' }),
];

const emergency: ParseCase[] = (
  [
    ['112', 'DE'], ['112', 'BR'], ['190', 'BR'], ['192', 'BR'], ['911', 'US'], ['911', 'MX'], ['000', 'AU'], ['999', 'GB'], ['111', 'NZ'],
    ['10111', 'ZA'], ['155', 'TR'], ['1414', 'CH'], ['116123', 'DE'], ['1800', 'AU'], ['100', 'IN'], ['+49112', 'DE'], ['+55190', 'BR'],
    ['+1911', 'US'], ['+44999', 'GB'], ['+61000', 'AU'], ['+33112', 'FR'], ['+351112', 'PT'], ['+34112', 'ES'], ['+39112', 'IT'],
  ] as const
).map(([text, region]) => refuses(`short-${region}-${text}`, 'plan', text, region));

const nonGeographic: ParseCase[] = (
  ['+800 12345678', '+808 12345678', '+870 301234567', '+878 101234567890', '+881 612345678', '+882 390123456789', '+883 510012345', '+888 12345678901', '+979 123456789'] as const
).flatMap((text) => [
  refuses(`non-geographic-${text.slice(1, 4)}`, 'plan', text, 'BR', 'nonGeographic'),
  refuses(`non-geographic-${text.slice(1, 4)}-business`, 'plan', text, 'BR', 'nonGeographic', { purpose: 'business' }),
]);

/** Accepted only for her own "WhatsApp for clients". */
const businessOnly = (id: string, text: string, region: string, e164: string): ParseCase[] => [
  refuses(`${id}-client`, 'plan', text, region, 'notAContactType'),
  accepts(`${id}-business`, 'plan', text, region, e164, { purpose: 'business', numberKind: 'business' }),
];

/** Refused for both. */
const neverContact = (id: string, text: string, region: string): ParseCase[] => [
  refuses(`${id}-client`, 'plan', text, region, 'notAContactType'),
  refuses(`${id}-business`, 'plan', text, region, 'notAContactType', { purpose: 'business' }),
];

const kinds: ParseCase[] = [
  ...businessOnly('br-toll-free', '0800 123 456', 'BR', '+55800123456'),
  ...businessOnly('br-shared-cost', '4004-1234', 'BR', '+5540041234'),
  ...businessOnly('us-toll-free', '(800) 234-5678', 'US', '+18002345678'),
  ...businessOnly('gb-company', '055 1234 5678', 'GB', '+445512345678'),
  ...businessOnly('gb-toll-free', '0800 123 4567', 'GB', '+448001234567'),
  ...businessOnly('de-company', '+49 18500123456', 'DE', '+4918500123456'),
  ...businessOnly('fr-shared-cost', '0884 012 345', 'FR', '+33884012345'),
  ...businessOnly('pt-company', '707 123 456', 'PT', '+351707123456'),
  ...businessOnly('ch-company', '058 123 45 67', 'CH', '+41581234567'),
  ...businessOnly('ar-company', '0810 123 4567', 'AR', '+548101234567'),
  ...neverContact('br-premium', '0500 123 456', 'BR'),
  ...neverContact('us-premium', '(900) 234-5678', 'US'),
  ...neverContact('gb-premium', '0901 234 5678', 'GB'),
  ...neverContact('gb-pager', '07640 123456', 'GB'),
  ...neverContact('ch-pager', '074 012 34 56', 'CH'),
  ...neverContact('ch-voicemail', '0860 12 345 67 89', 'CH'),
  ...neverContact('pt-voicemail', '600 110 000', 'PT'),
  ...neverContact('it-premium', '899 123 456', 'IT'),
  accepts('gb-voip', 'plan', '056 1234 5678', 'GB', '+445612345678', { numberKind: 'voip' }),
  accepts('fr-voip', 'plan', '09 12 34 56 78', 'FR', '+33912345678', { numberKind: 'voip' }),
  accepts('gb-personal', 'plan', '070 1234 5678', 'GB', '+447012345678', { numberKind: 'personal' }),
  accepts('br-mobile-business', 'plan', '(11) 96123-4567', 'BR', '+5511961234567', { purpose: 'business', numberKind: 'mobile' }),
];

// Decision G: a shared code keeps the chosen country; nothing chosen and no sure answer gives no country.
const shared: ParseCase[] = [
  accepts('shared-1-us-chosen', 'plan', '+1 416 555 0123', 'US', '+14165550123', { country: 'US' }),
  accepts('shared-1-ca-chosen', 'plan', '+1 201 555 0123', 'CA', '+12015550123', { country: 'CA' }),
  accepts('shared-1-pr-chosen', 'plan', '(201) 555-0123', 'PR', '+12015550123', { country: 'PR' }),
  accepts('shared-1-sure-ca', 'plan', '+1 416 555 0123', 'BR', '+14165550123', { country: 'CA' }),
  accepts('shared-1-sure-us', 'plan', '+1 201 555 0123', null, '+12015550123', { country: 'US' }),
  accepts('shared-44-sure-gb', 'plan', '+44 7400 123456', 'BR', '+447400123456', { country: 'GB' }),
  accepts('shared-44-sure-gg', 'plan', '+44 7781 123456', 'BR', '+447781123456', { country: 'GG' }),
  accepts('shared-44-gb-chosen', 'plan', '+44 7781 123456', 'GB', '+447781123456', { country: 'GB' }),
  accepts('shared-44-im', 'plan', '+44 7924 123456', 'BR', '+447924123456', { country: null }),
  accepts('shared-44-im-chosen', 'plan', '07924 123456', 'IM', '+447924123456', { country: 'IM' }),
  accepts('shared-7-ru', 'plan', '+7 912 345 67 89', 'BR', '+79123456789', { country: 'RU' }),
  accepts('shared-7-kz', 'plan', '+7 771 000 9998', 'BR', '+77710009998', { country: 'KZ' }),
  accepts('shared-7-kz-in-ru', 'plan', '8 771 000 99 98', 'RU', '+77710009998', { country: 'RU' }),
  accepts('shared-39', 'plan', '+39 312 345 6789', 'BR', '+393123456789', { country: null }),
  accepts('shared-39-it-chosen', 'plan', '+39 312 345 6789', 'IT', '+393123456789', { country: 'IT' }),
  accepts('shared-39-va-chosen', 'plan', '312 345 6789', 'VA', '+393123456789', { country: 'VA' }),
  accepts('shared-61', 'plan', '+61 412 345 678', 'BR', '+61412345678', { country: null }),
  accepts('shared-61-au', 'plan', '0412 345 678', 'AU', '+61412345678', { country: 'AU' }),
  accepts('shared-358', 'plan', '+358 41 2345678', null, '+358412345678', { country: null }),
  accepts('shared-212', 'plan', '+212 612 345678', 'BR', '+212612345678', { country: null }),
  accepts('shared-590', 'plan', '+590 690 12 34 56', 'BR', '+590690123456', { country: null }),
  accepts('shared-599', 'plan', '+599 717 1234', 'BR', '+5997171234', { country: 'BQ' }),
  accepts('shared-262', 'plan', '+262 692 12 34 56', 'BR', '+262692123456', { country: 'RE' }),
];

export const planRows: readonly ParseCase[] = [...short, ...southAfrica, ...colombia, ...emergency, ...nonGeographic, ...kinds, ...shared];
