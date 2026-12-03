// D116 (home visits, lite): the one owner of the rules (app/booking/where.ts), the draft's "Where?" choice, what
// createBooking carries, how the page reads the server's answer, and the calendar entry of a home visit.

import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';

import { describe, expect, it } from 'vitest';

import { bookingView, parseBookingOutcome, parsePublicPage, parseWireBooking, visitModeOf } from '../../src/api/parse';
import type { BookingState } from '../../src/app/booking/machine';
import { emptyDraft, initialState, reduce, type BookingEvent } from '../../src/app/booking/machine';
import { parseDraft, serializeDraft } from '../../src/app/booking/store';
import { addressNextKey, atClientHomeField, heroPlace, homeNoteKey, isHomeVisit, mentionsHomeVisits, offersWhereChoice } from '../../src/app/booking/where';
import type { ProfessionalLite, PublicProfile, VisitMode, WireProfile } from '../../src/api/types';
import { makeTranslate } from '../../src/i18n';
import { buildIcs, calendarEvent, googleCalendarUrl } from '../../src/lib/ics';
import { buildCreateRequest } from '../../src/routes/booking/submit';

const PLACE = {
  lines: ['Rua Augusta 1200, sala 4', 'São Paulo 01304-001'],
  maps: {
    apple: 'https://maps.apple.com/?address=Rua%20Augusta%201200',
    google: 'https://www.google.com/maps/search/?api=1&query=Rua%20Augusta%201200',
  },
};

function wireProfile(overrides: Partial<WireProfile> = {}): WireProfile {
  return {
    schemaVersion: 1,
    slug: 'maria',
    displayName: 'Maria Beauty',
    regionCode: 'BR',
    timeZoneID: 'America/Sao_Paulo',
    currencyCode: 'BRL',
    locales: ['pt-BR', 'en'],
    credentials: [],
    services: [{ id: 'a', name: 'Glow', durationMinutes: 60 }],
    addOns: [],
    booking: { acceptingBookings: true, requiresApproval: false, maxGuests: 2, maxDaysAhead: 60 },
    policy: { freeWindowHours: 24, clientCanReschedule: true, afterWindowCancel: 'allow', afterWindowReschedule: 'request', askConfirmation: true, graceMinutes: 15 },
    rulesText: {},
    inboxKey: { keyId: 'k', alg: 'hpke-v1', pub: 'p' },
    updatedAt: '2026-10-01T00:00:00.000Z',
    ...overrides,
  };
}

function makeProfile(overrides: Partial<WireProfile> = {}): PublicProfile {
  return parsePublicPage({ profile: wireProfile(overrides), intakeAvailable: false, features: {}, serverTime: '2026-10-01T00:00:00.000Z' });
}

function pro(visitMode: VisitMode | undefined, extra: Partial<ProfessionalLite> = {}): Pick<ProfessionalLite, 'visitMode' | 'city' | 'serviceArea' | 'whatsappE164'> {
  return { ...(visitMode === undefined ? {} : { visitMode }), ...extra };
}

const booked = { status: 'confirmed', bookingId: 'bk1', manageToken: 'abc', startsAt: '2026-10-01T18:00:00Z', endsAt: '2026-10-01T19:00:00Z', timeZoneID: 'America/Sao_Paulo', serviceName: 'Glow', emailSent: false } as const;

function readyState(atClientHome: boolean): BookingState {
  const events: BookingEvent[] = [
    { type: 'chooseService', serviceId: 'a', addOnIds: [] },
    { type: 'setWhere', atClientHome },
    { type: 'chooseSlot', startsAt: '2026-10-02T13:00:00Z', holdExpiresAt: null },
    { type: 'setDetails', name: 'Helena Duarte', phoneCountry: 'BR', phoneInput: '11 91234 5678', phoneE164: '+5511912345678', email: 'helena@example.com' },
    { type: 'verified', proof: { method: 'email', proof: 'p' }, target: 'x' },
  ];
  return events.reduce(reduce, initialState(emptyDraft('maria', 'BR', 'key')));
}

describe('the hero line under her name (Bk-1)', () => {
  it('studio: her city, or nothing without one; a page from before D116 is a studio', () => {
    expect(heroPlace(pro('studio', { city: 'São Paulo' }))).toEqual({ icon: 'pin', key: null, params: { city: 'São Paulo' } });
    expect(heroPlace(pro(undefined, { city: 'São Paulo' }))).toEqual({ icon: 'pin', key: null, params: { city: 'São Paulo' } });
    expect(heroPlace(pro('studio'))).toBeNull();
  });

  it('studio: an area she typed before choosing studio is never shown', () => {
    expect(heroPlace(makeProfile({ visitMode: 'studio', city: 'São Paulo', serviceArea: 'Zona Sul' }))).toEqual({ icon: 'pin', key: null, params: { city: 'São Paulo' } });
  });

  it('clientHomes: "Home visits", with her area when she gave one (her city is not the line)', () => {
    expect(heroPlace(pro('clientHomes', { city: 'São Paulo' }))).toEqual({ icon: 'house', key: 'where.hero.homeVisits', params: {} });
    expect(heroPlace(pro('clientHomes', { city: 'São Paulo', serviceArea: 'Zona Sul e Centro' }))).toEqual({ icon: 'house', key: 'where.hero.homeVisitsArea', params: { area: 'Zona Sul e Centro' } });
  });

  it('both: "{city} · Home visits too", or "Home visits too" without a city', () => {
    expect(heroPlace(pro('both', { city: 'São Paulo', serviceArea: 'Zona Sul' }))).toEqual({ icon: 'house', key: 'where.hero.both', params: { city: 'São Paulo' } });
    expect(heroPlace(pro('both'))).toEqual({ icon: 'house', key: 'where.hero.bothNoCity', params: {} });
  });

  it('every hero key exists in every catalog with exactly the placeholders the rule passes', () => {
    for (const id of ['en', 'pt-BR', 'de', 'ar', 'hi', 'en-GB', 'es-419']) {
      const catalog = JSON.parse(readFileSync(resolve(process.cwd(), `src/i18n/${id}.json`), 'utf8')) as Record<string, string>;
      expect(catalog['where.hero.homeVisitsArea']).toContain('{area}');
      expect(catalog['where.hero.both']).toContain('{city}');
      expect(catalog['where.hero.homeVisits']).not.toContain('{');
      expect(catalog['where.hero.bothNoCity']).not.toContain('{');
    }
  });
});

describe('reading the public profile (API.md section 4)', () => {
  it('an absent or unknown mode reads as studio; her words are trimmed and a blank one is absent', () => {
    expect(visitModeOf(undefined)).toBe('studio');
    expect(visitModeOf('somewhereElse')).toBe('studio');
    expect(visitModeOf('both')).toBe('both');
    expect(makeProfile().visitMode).toBe('studio');
    const both = makeProfile({ visitMode: 'both', city: '  São Paulo ', serviceArea: ' Zona Sul ' });
    expect(both).toMatchObject({ visitMode: 'both', city: 'São Paulo', serviceArea: 'Zona Sul' });
    expect(makeProfile({ visitMode: 'clientHomes', serviceArea: '   ' })).not.toHaveProperty('serviceArea');
    expect(makeProfile({ visitMode: 'studio', serviceArea: 'Zona Sul' })).not.toHaveProperty('serviceArea');
  });

  it('only a both page asks "Where?"; both and clientHomes say how the address is asked', () => {
    expect(offersWhereChoice(pro('both'))).toBe(true);
    expect(offersWhereChoice(pro('clientHomes'))).toBe(false);
    expect(offersWhereChoice(pro('studio'))).toBe(false);
    expect(offersWhereChoice(pro(undefined))).toBe(false);
    expect(mentionsHomeVisits(pro('clientHomes'))).toBe(true);
    expect(mentionsHomeVisits(pro('both'))).toBe(true);
    expect(mentionsHomeVisits(pro(undefined))).toBe(false);
  });

  it('the address lines name WhatsApp only when her page has the number', () => {
    expect(homeNoteKey({ whatsappE164: '+5511912345678' })).toBe('where.homeNote');
    expect(homeNoteKey({})).toBe('where.homeNoteNoWhatsApp');
    expect(addressNextKey({ whatsappE164: '+5511912345678' })).toBe('where.addressNext');
    expect(addressNextKey({})).toBe('where.addressNextNoWhatsApp');
  });
});

describe('the "Where?" choice in the draft', () => {
  it('starts at her place, changes with setWhere and keeps the chosen time (the length does not change)', () => {
    let state = initialState(emptyDraft('maria', 'BR', 'key'));
    expect(state.draft.atClientHome).toBe(false);
    state = reduce(reduce(state, { type: 'chooseService', serviceId: 'a', addOnIds: [] }), { type: 'chooseSlot', startsAt: '2026-10-02T13:00:00Z', holdExpiresAt: '2026-10-02T12:05:00Z' });
    const home = reduce(state, { type: 'setWhere', atClientHome: true });
    expect(home.draft.atClientHome).toBe(true);
    expect(home.draft.startsAt).toBe('2026-10-02T13:00:00Z');
    expect(home.draft.holdExpiresAt).toBe('2026-10-02T12:05:00Z');
    expect(reduce(home, { type: 'setWhere', atClientHome: true })).toBe(home);
  });

  it('is kept with the draft across a reload, and read defensively', () => {
    const home = reduce(initialState(emptyDraft('maria', 'BR', 'key')), { type: 'setWhere', atClientHome: true });
    expect(parseDraft(serializeDraft(home.draft), 'maria', 'BR').atClientHome).toBe(true);
    expect(parseDraft(JSON.stringify({ v: 1, draft: { slug: 'maria', atClientHome: 'yes' } }), 'maria', 'BR').atClientHome).toBe(false);
    expect(parseDraft(JSON.stringify({ v: 1, draft: { slug: 'maria' } }), 'maria', 'BR').atClientHome).toBe(false);
  });

  it('is cleared with the draft when the attempt is reset', () => {
    const home = reduce(initialState(emptyDraft('maria', 'BR', 'key')), { type: 'setWhere', atClientHome: true });
    expect(reduce(home, { type: 'reset' }).draft.atClientHome).toBe(false);
  });
});

describe('what createBooking carries (API.md 5.8)', () => {
  it('both: atClientHome true only when she chose "At your home"', () => {
    const both = makeProfile({ visitMode: 'both' });
    expect(buildCreateRequest(both, readyState(true), 'pt-BR', { note: '' })).toMatchObject({ atClientHome: true });
    expect(buildCreateRequest(both, readyState(false), 'pt-BR', { note: '' })).not.toHaveProperty('atClientHome');
  });

  it('never on a studio or clientHomes page, even with a choice left in the draft', () => {
    for (const visitMode of [undefined, 'studio', 'clientHomes'] as const) {
      const page = makeProfile(visitMode === undefined ? {} : { visitMode });
      expect(buildCreateRequest(page, readyState(true), 'pt-BR', { note: '' })).not.toHaveProperty('atClientHome');
    }
    expect(atClientHomeField(pro('studio'), true)).toEqual({});
    expect(atClientHomeField(pro('both'), true)).toEqual({ atClientHome: true });
  });

  it('no address ever travels: the request has no field for one', () => {
    const request = buildCreateRequest(makeProfile({ visitMode: 'both' }), readyState(true), 'pt-BR', { note: '' });
    expect(JSON.stringify(request)).not.toMatch(/address|street|lines/i);
  });
});

describe("the server's answer decides a home visit", () => {
  it('createBooking: true is kept, anything else is a visit at her place', () => {
    const home = parseBookingOutcome({ ...booked, atClientHome: true });
    expect(isHomeVisit(home.status === 'confirmed' ? home : null)).toBe(true);
    expect(parseBookingOutcome({ ...booked, atClientHome: 'true' })).not.toHaveProperty('atClientHome');
    expect(parseBookingOutcome(booked)).not.toHaveProperty('atClientHome');
  });

  it('getBooking: a home visit never shows her address, even if one came with it', () => {
    const wire = {
      bookingId: 'bk1', status: 'confirmed', phase: 'upcoming', slug: 'maria', startsAt: booked.startsAt, endsAt: booked.endsAt, serverTime: booked.startsAt,
      durationMinutes: 60, rescheduleCount: 0, service: { id: 'a', name: 'Glow' }, addOns: [], guestCount: 0, professional: { displayName: 'Maria Beauty' },
      policy: {}, actions: {}, client: { name: 'Helena Duarte' }, rulesText: {}, intakeRequired: false, timeZoneID: 'America/Sao_Paulo', tokenExpiresAt: booked.endsAt,
      location: PLACE,
    };
    const lite = makeProfile({ visitMode: 'both' });
    const home = bookingView(parseWireBooking({ ...wire, atClientHome: true }), lite);
    expect(isHomeVisit(home)).toBe(true);
    expect(home.location).toBeUndefined();
    const studio = bookingView(parseWireBooking(wire), lite);
    expect(isHomeVisit(studio)).toBe(false);
    expect(studio.location?.lines).toEqual(PLACE.lines);
    expect(bookingView(parseWireBooking({ ...wire, atClientHome: false }), lite)).not.toHaveProperty('atClientHome');
  });
});

describe('the calendar entry of a home visit', () => {
  const catalog = JSON.parse(readFileSync(resolve(process.cwd(), 'src/i18n/en.json'), 'utf8')) as Record<string, string>;
  const t = makeTranslate(catalog, 'en');
  const details = { bookingId: 'bk1', startsAt: booked.startsAt, endsAt: booked.endsAt, serviceNames: ['Glow'], professional: { displayName: 'Maria Beauty', city: 'São Paulo' }, place: PLACE };

  it('has no LOCATION at all (not even her city) and no map link', () => {
    const entry = calendarEvent({ ...details, atClientHome: true }, 'https://bellohub.app/maria', t, 'en');
    expect(entry).not.toHaveProperty('location');
    const file = buildIcs(entry, Date.parse('2026-10-08T12:00:00Z')).replace(/\r\n /g, '');
    expect(file).not.toContain('LOCATION');
    expect(file).not.toContain('São Paulo');
    expect(file).not.toContain('maps');
    expect(file).toContain('https://bellohub.app/maria');
    const google = decodeURIComponent(googleCalendarUrl(entry));
    expect(google).not.toContain('location=');
    expect(google).not.toContain('maps');
  });

  it('a visit at her place keeps the address and the map link, and her city without an address', () => {
    expect(calendarEvent(details, 'https://bellohub.app/maria', t, 'en').location).toBe('Rua Augusta 1200, sala 4, São Paulo 01304-001');
    expect(calendarEvent({ ...details, place: undefined }, 'https://bellohub.app/maria', t, 'en').location).toBe('São Paulo');
  });
});
