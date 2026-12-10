// D116 (home visits): where the visit takes place, the one owner of every rule about it on the page. A professional
// works at her place (`studio`), only at her clients' homes (`clientHomes`) or both, the client choosing on Bk-2. The
// pages never show the studio address for a home visit. The client's own address is asked on Bk-2 and travels sealed
// after the booking (D236, app/booking/homeAddress.ts); createBooking never carries it. Whether a booking IS a home
// visit is always the server's answer (`atClientHome` of createBooking and getBooking), never the draft alone.

import type { ProfessionalLite, VisitMode } from '../../api/types';

type Place = Pick<ProfessionalLite, 'visitMode' | 'city' | 'serviceArea'>;

/** The line under her name on Bk-1. `key` null: the line is her city alone (no catalog key needed). */
export interface HeroPlace {
  readonly icon: 'pin' | 'house';
  readonly key: 'where.hero.homeVisits' | 'where.hero.homeVisitsArea' | 'where.hero.both' | 'where.hero.bothNoCity' | null;
  /** Her own words (city, area), each shown isolated (`<bdi>`) inside the sentence. */
  readonly params: Readonly<Record<string, string>>;
}

export function modeOf(pro: Pick<ProfessionalLite, 'visitMode'>): VisitMode {
  return pro.visitMode ?? 'studio';
}

/**
 * studio: her city, when she published one; clientHomes: "Home visits", with her area when she gave one; both:
 * "{city} · Home visits too", or "Home visits too" without a city.
 */
export function heroPlace(pro: Place): HeroPlace | null {
  switch (modeOf(pro)) {
    case 'studio':
      return pro.city === undefined ? null : { icon: 'pin', key: null, params: { city: pro.city } };
    case 'clientHomes':
      return pro.serviceArea === undefined
        ? { icon: 'house', key: 'where.hero.homeVisits', params: {} }
        : { icon: 'house', key: 'where.hero.homeVisitsArea', params: { area: pro.serviceArea } };
    case 'both':
      return pro.city === undefined
        ? { icon: 'house', key: 'where.hero.bothNoCity', params: {} }
        : { icon: 'house', key: 'where.hero.both', params: { city: pro.city } };
  }
}

/** Only a `both` page asks "Where?"; on `clientHomes` every booking is a home visit and the server says so. */
export function offersWhereChoice(pro: Pick<ProfessionalLite, 'visitMode'>): boolean {
  return modeOf(pro) === 'both';
}

/** Whether her page offers home visits at all (both and clientHomes). */
export function mentionsHomeVisits(pro: Pick<ProfessionalLite, 'visitMode'>): boolean {
  return modeOf(pro) !== 'studio';
}

/**
 * What createBooking carries about the place: `atClientHome: true` only on a `both` page when she chose "At your
 * home". Never on a studio page (the server refuses it) and never on `clientHomes` (the server forces it), so a
 * draft left over from another mode cannot change a booking.
 */
export function atClientHomeField(pro: Pick<ProfessionalLite, 'visitMode'>, chosenHome: boolean): { atClientHome?: true } {
  return offersWhereChoice(pro) && chosenHome ? { atClientHome: true } : {};
}

/** The server's word on a booking or a result: a home visit or not. */
export function isHomeVisit(answer: { readonly atClientHome?: true } | null | undefined): boolean {
  return answer?.atClientHome === true;
}

