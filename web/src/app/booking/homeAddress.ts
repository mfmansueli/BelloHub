// D236: the client's address for a home visit, the one owner of its rules on the page. A page that offers home visits
// asks for it on Bk-2 (always on `clientHomes`, on `both` when she chose "At your home"). The fields follow her
// business country (a neighbourhood where addresses use one, the postal code's shape), and only the shape is checked:
// no lookup service ever sees it. It travels sealed (kind `address`, docs/06 section 3.4), sent with the booking's
// personal link once the booking exists, so the server only ever holds an opaque envelope. An address that may be
// outside her area is a gentle note, never a block: she decides.

import type { ProfessionalLite } from '../../api/types';
import { cleanText, placeLine } from './addressOrder';
import { modeOf } from './where';

export interface HomeAddress {
  readonly street: string;
  /** Apartment, floor, building: optional. */
  readonly extra: string;
  /** Neighbourhood (bairro, colonia, mahalle ...): asked only where addresses use one, optional. */
  readonly area: string;
  readonly city: string;
  readonly postal: string;
  /** How to find it (gate code, landmark): optional. */
  readonly directions: string;
}

export const EMPTY_ADDRESS: HomeAddress = { street: '', extra: '', area: '', city: '', postal: '', directions: '' };

export const ADDRESS_FIELDS = ['street', 'extra', 'area', 'city', 'postal', 'directions'] as const;
export type AddressField = (typeof ADDRESS_FIELDS)[number];

/** The longest each field may be; the sealed payload stays under the server's 4 KB cap for an address. */
export const ADDRESS_MAX: Readonly<Record<AddressField, number>> = { street: 120, extra: 80, area: 80, city: 80, postal: 12, directions: 300 };

export interface AddressFormat {
  /** Whether addresses in the country name a neighbourhood. */
  readonly area: boolean;
  /** The postal code's shape; null where the country has none (no field). */
  readonly postal: RegExp | null;
}

/** Postal codes that are digits only, by length. */
const digits = (length: number): RegExp => new RegExp(`^\\d{${length}}$`);

const FORMATS: Readonly<Record<string, AddressFormat>> = {
  BR: { area: true, postal: /^\d{5}-?\d{3}$/ },
  PT: { area: false, postal: /^\d{4}-?\d{3}$/ },
  ES: { area: false, postal: digits(5) },
  MX: { area: true, postal: digits(5) },
  US: { area: false, postal: /^\d{5}(-\d{4})?$/ },
  GB: { area: false, postal: /^[A-Z]{1,2}\d[A-Z\d]? ?\d[A-Z]{2}$/i },
  IT: { area: false, postal: digits(5) },
  FR: { area: false, postal: digits(5) },
  DE: { area: false, postal: digits(5) },
  AT: { area: false, postal: digits(4) },
  CH: { area: false, postal: digits(4) },
  TR: { area: true, postal: digits(5) },
  ID: { area: true, postal: digits(5) },
  IN: { area: true, postal: /^\d{6}$|^\d{3} \d{3}$/ },
  AR: { area: true, postal: /^([A-Z]\d{4}[A-Z]{3}|\d{4})$/i },
  CO: { area: true, postal: digits(6) },
  CL: { area: true, postal: digits(7) },
  PE: { area: true, postal: digits(5) },
  SA: { area: true, postal: /^\d{5}(-\d{4})?$/ },
  EG: { area: true, postal: digits(5) },
  AE: { area: true, postal: null },
  QA: { area: true, postal: null },
};

/** Anywhere else: a neighbourhood is not asked and a postal code is optional, letters, digits, spaces and dashes. */
const OTHER: AddressFormat = { area: false, postal: /^[A-Za-z0-9][A-Za-z0-9 -]{1,10}$/ };

export function addressFormat(country: string | undefined): AddressFormat {
  return FORMATS[(country ?? '').toUpperCase()] ?? OTHER;
}

/** Whether the postal code must be given: only where the country has a known shape for it. */
export function postalRequired(country: string | undefined): boolean {
  const code = (country ?? '').toUpperCase();
  return FORMATS[code] !== undefined && FORMATS[code].postal !== null;
}

/** Whether Bk-2 asks for the address: every booking of a home-visits-only page, a `both` page when she chose home. */
export function needsAddress(pro: Pick<ProfessionalLite, 'visitMode'>, chosenHome: boolean): boolean {
  const mode = modeOf(pro);
  return mode === 'clientHomes' || (mode === 'both' && chosenHome);
}

export type AddressProblem = 'required' | 'postalInvalid';

/** What is missing or misshapen, per field; empty when the address can be sent. Shape only, never a lookup. */
export function addressProblems(address: HomeAddress, country: string | undefined): Partial<Record<AddressField, AddressProblem>> {
  const format = addressFormat(country);
  const problems: Partial<Record<AddressField, AddressProblem>> = {};
  if (address.street.trim() === '') problems.street = 'required';
  if (address.city.trim() === '') problems.city = 'required';
  const postal = address.postal.trim();
  if (format.postal !== null) {
    if (postal === '') {
      if (postalRequired(country)) problems.postal = 'required';
    } else if (!format.postal.test(postal)) {
      problems.postal = 'postalInvalid';
    }
  }
  return problems;
}

/** Lowercase, without accents or punctuation, single spaces: "São  Paulo" and "sao paulo" are one city. */
export function placeKey(text: string): string {
  return text
    .normalize('NFD')
    .replace(/\p{M}/gu, '')
    .toLowerCase()
    .replace(/[^\p{L}\p{N}]+/gu, ' ')
    .trim();
}

/**
 * Whether the address may be outside where she works: her city and her service area are what the page knows. True
 * only when she published one of them and neither the client's city nor her neighbourhood appears in them. A gentle
 * note, never a block (her area is free text: "Zona Sul e Centro" says nothing a page could check for certain).
 */
export function mayBeOutsideArea(address: HomeAddress, pro: Pick<ProfessionalLite, 'city' | 'serviceArea'>): boolean {
  const city = placeKey(address.city);
  if (city === '') return false;
  const known = [pro.city, pro.serviceArea].filter((text): text is string => text !== undefined && placeKey(text) !== '').map(placeKey);
  if (known.length === 0) return false;
  const area = placeKey(address.area);
  const words = (text: string): string => ` ${text} `;
  return !known.some((place) => place === city || words(place).includes(words(city)) || words(city).includes(words(place)) || (area !== '' && words(place).includes(words(area))));
}

/** The address as the professional reads it in the app (VisitAddress.lines), one line per part (a part left empty is
 * left out): the street and the apartment, the neighbourhood, then the city and the postal code in the country's order. */
export function addressLines(address: HomeAddress, country: string | undefined): string[] {
  const first = [cleanText(address.street), cleanText(address.extra)].filter(Boolean).join(', ');
  return [first, cleanText(address.area), placeLine(address.city, address.postal, country)].filter(Boolean);
}

/** The sealed payload (kind `address`, docs/06 section 3.4). Optional parts are left out when empty. */
export interface AddressPayload {
  readonly schema: 1;
  readonly bookingId: string;
  readonly address: {
    readonly country: string;
    readonly street: string;
    readonly extra?: string;
    readonly area?: string;
    readonly city: string;
    readonly postal?: string;
    readonly directions?: string;
  };
  readonly submittedAt: string;
}

export function addressPayload(address: HomeAddress, country: string, bookingId: string, now: Date): AddressPayload {
  const part = (field: AddressField): string => address[field].trim().slice(0, ADDRESS_MAX[field]);
  const optional = (field: 'extra' | 'area' | 'postal' | 'directions'): Record<string, string> => (part(field) === '' ? {} : { [field]: part(field) });
  return {
    schema: 1,
    bookingId,
    address: { country: country.toUpperCase(), street: part('street'), ...optional('extra'), ...optional('area'), city: part('city'), ...optional('postal'), ...optional('directions') },
    submittedAt: now.toISOString(),
  };
}

/** A stored address read defensively: anything unexpected is an empty field. */
export function parseAddress(value: unknown): HomeAddress {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) return EMPTY_ADDRESS;
  const record = value as Record<string, unknown>;
  const field = (name: AddressField): string => {
    const value = record[name];
    return typeof value === 'string' ? value.slice(0, ADDRESS_MAX[name]) : '';
  };
  return { street: field('street'), extra: field('extra'), area: field('area'), city: field('city'), postal: field('postal'), directions: field('directions') };
}

export function isEmptyAddress(address: HomeAddress): boolean {
  return ADDRESS_FIELDS.every((field) => address[field].trim() === '');
}
