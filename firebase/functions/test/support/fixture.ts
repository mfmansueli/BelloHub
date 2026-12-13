import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import type { AvailabilitySettings, VisitTiming } from '../../src/lib/freeSlots.js';
import type { CancellationPolicy } from '../../src/lib/rules.js';

/** One case of the shared rules fixture, produced by running the iOS Swift rule types (scripts/rules-fixtures). */
export interface FreeSlotsCase {
  name: string;
  input: {
    now: string;
    day: string;
    durationMinutes: number;
    stepMinutes: number;
    settings: AvailabilitySettings;
    /** A third element is the visit's extra and processing time (D56). */
    appointments: ([string, string] | [string, string, VisitTiming])[];
    blocks: [string, string][];
    timing: VisitTiming;
    compact: boolean;
    shortestOfferMinutes: number;
  };
  /** Every free start. */
  expected: string[];
  /** The starts shown first (D56 compact day). */
  recommended: string[];
}

export interface CancellationCase {
  name: string;
  policy: CancellationPolicy;
  startsAt: string;
  now: string;
  rescheduleCount: number;
  expected: {
    cancel: string;
    reschedule: string;
    isInsideFreeWindow: boolean;
    cancellationWouldBeLate: boolean;
    hoursUntilStart: number;
  };
}

export interface LateCancellationCase {
  name: string;
  policy: CancellationPolicy;
  startsAt: string;
  cancelledAt: string;
  expected: boolean;
}

export interface RegistrationQuotaCase {
  ledgerCount: number;
  serverCount?: number;
  hasActivePlan: boolean;
  forNewClients: number;
  expected: { decision: 'allowed' | 'needsSubscription' | 'allowedPartially'; count?: number; used: number; remainingFree: number };
}

/** D183: options inside a service, the visit's length and price, as the Swift `ServiceOptionRules` answers them. */
export interface ServiceOptionsCase {
  name: string;
  service: {
    id: string;
    name: string;
    durationMinutes: number;
    optionChoice?: 'one' | 'oneOrMore';
    options?: { id: string; name: string; minutes: number; price?: number }[];
  };
  optionIds: string[];
  addOnMinutes: number[];
  guests: number;
  expected: {
    valid: boolean;
    shortestMinutes: number;
    serviceName?: string;
    serviceMinutes?: number;
    totalMinutes?: number;
    price?: number | null;
  };
}

/**
 * Booking page's "What clients see" (MR-BB6 to BB10): the sample day `SlotPreviewBuilder` shows on her iPhone, with the
 * calculator input it used. `recommended` is the preview's "shown first" and `expected` minus it is "also open".
 */
export interface SlotPreviewCase extends FreeSlotsCase {
  preview: {
    now: string;
    stepMinutes: number;
    compact: boolean;
    minNoticeHours: number;
    services: { name: string; durationMinutes: number; position: number }[];
    sampleVisit: [string, number] | null;
    shownFirst: string[];
    alsoBookable: string[];
  };
}

export interface RulesFixture {
  slotStepMinutes: number;
  freeSlots: FreeSlotsCase[];
  slotPreview: SlotPreviewCase[];
  cancellation: CancellationCase[];
  lateCancellation: LateCancellationCase[];
  registrationQuota: RegistrationQuotaCase[];
  serviceOptions: ServiceOptionsCase[];
}

export function loadRulesFixture(): RulesFixture {
  const path = fileURLToPath(new URL('../fixtures/rules.fixture.json', import.meta.url));
  return JSON.parse(readFileSync(path, 'utf8')) as RulesFixture;
}
