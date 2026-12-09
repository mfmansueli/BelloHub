// From the wire (API.md) to what the screens render. Each parser verifies the fields the page cannot render
// without and trusts the rest of the shape (the server is ours); a response that fails becomes a friendly error
// page instead of an exception in a component. The derived fields (first name, rules as lines, the professional's
// full profile beside a booking) are computed here once so no screen repeats them.

import { ApiError } from './errors';
import type {
  BookedResult,
  BookingGate,
  BookingOutcome,
  BookingView,
  PublicLocation,
  FormContext,
  FormLinkContext,
  FormQuestion,
  FoundBooking,
  HoldResponse,
  LateResponse,
  MovedResponse,
  OfferedHold,
  PortalView,
  PhotoPurpose,
  TextInput,
  ProfessionalLite,
  ConsentDocument,
  PublicConsent,
  PublicForm,
  PublicFormQuestion,
  PublicFormQuestionKind,
  PublicProfile,
  QuestionKind,
  RulesByLocale,
  SendCodeResponse,
  SlotsResponse,
  VisitMode,
  WireBooking,
  WireFormContext,
  WireFormLinkContext,
  WireHoldResponse,
  WirePortal,
  WireProfile,
  WireSlotsResponse,
} from './types';
import { DEFAULT_LOCALE, isLocaleId, type LocaleId } from '../lib/locales';
import type { PolicyValues } from '../lib/policy';

function bad(): never {
  throw new ApiError('server');
}

function record(value: unknown): Record<string, unknown> {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) return bad();
  return value as Record<string, unknown>;
}

function text(value: unknown): string {
  return typeof value === 'string' ? value : bad();
}

function list(value: unknown): unknown[] {
  return Array.isArray(value) ? (value as unknown[]) : bad();
}

function whole(value: unknown): number {
  return typeof value === 'number' && Number.isFinite(value) ? value : bad();
}

/** The page talks about her by first name: the first word of what she published. */
export function firstNameOf(displayName: string): string {
  return displayName.trim().split(/\s+/)[0] ?? displayName;
}

/** Her app publishes one text per language; the page shows it as lines (blank lines are separators). */
export function rulesFromText(rulesText: unknown): RulesByLocale {
  if (typeof rulesText !== 'object' || rulesText === null) return {};
  const out: Record<string, { text: string }[]> = {};
  for (const [locale, value] of Object.entries(rulesText as Record<string, unknown>)) {
    if (typeof value !== 'string') continue;
    const lines = value
      .split(/\r?\n/)
      .map((line) => line.replace(/^\s*[-•*]\s+/, '').trim())
      .filter((line) => line !== '')
      .map((line) => ({ text: line }));
    if (lines.length > 0) out[locale] = lines;
  }
  return out;
}

const APPLE_MAPS = /^https:\/\/maps\.apple\.com\/\?address=[A-Za-z0-9%._~-]+$/;
const GOOGLE_MAPS = /^https:\/\/www\.google\.com\/maps\/search\/\?api=1&query=[A-Za-z0-9%._~-]+$/;

/**
 * Where she works, only when it has the shape the server allows: one to three lines and both map links on the two
 * map hosts. Anything else is dropped rather than shown, so the page never links anywhere else.
 */
export function parseLocation(raw: unknown): PublicLocation | undefined {
  if (typeof raw !== 'object' || raw === null) return undefined;
  const value = raw as Record<string, unknown>;
  const lines = Array.isArray(value['lines']) ? value['lines'].filter((line): line is string => typeof line === 'string' && line.trim() !== '') : [];
  const maps = typeof value['maps'] === 'object' && value['maps'] !== null ? (value['maps'] as Record<string, unknown>) : {};
  const apple = maps['apple'];
  const google = maps['google'];
  if (lines.length === 0 || lines.length > 3 || typeof apple !== 'string' || typeof google !== 'string') return undefined;
  if (!APPLE_MAPS.test(apple) || !GOOGLE_MAPS.test(google)) return undefined;
  const directions = typeof value['directions'] === 'string' && value['directions'].trim() !== '' ? value['directions'] : undefined;
  return { lines, ...(directions === undefined ? {} : { directions }), maps: { apple, google } };
}

/** D116: an absent or unknown mode is a studio page (pages published before D116, a newer value this page does not know). */
export function visitModeOf(raw: unknown): VisitMode {
  return raw === 'clientHomes' || raw === 'both' ? raw : 'studio';
}

/** Her own short text (city, service area): trimmed, and absent when blank. */
function ownWords(raw: unknown): string | undefined {
  if (typeof raw !== 'string') return undefined;
  const value = raw.trim();
  return value === '' ? undefined : value;
}

/** D116: `atClientHome` is `true` or absent; anything else is read as absent (a visit at her place). */
function homeFlag(raw: unknown): { atClientHome?: true } {
  return raw === true ? { atClientHome: true } : {};
}

export function professionalLite(profile: WireProfile): ProfessionalLite {
  const offered = profile.locales.filter(isLocaleId);
  const locales: readonly LocaleId[] = offered.length > 0 ? offered : [DEFAULT_LOCALE];
  const visitMode = visitModeOf(profile.visitMode);
  const city = ownWords(profile.city);
  // The server drops the area on a studio page; the page does not show one there either.
  const serviceArea = visitMode === 'studio' ? undefined : ownWords(profile.serviceArea);
  return {
    slug: profile.slug,
    displayName: profile.displayName,
    firstName: firstNameOf(profile.displayName),
    ...(profile.businessName === undefined ? {} : { businessName: profile.businessName }),
    ...(profile.photo === undefined ? {} : { photo: profile.photo }),
    ...(profile.whatsappE164 === undefined ? {} : { whatsappE164: profile.whatsappE164 }),
    locales,
    defaultLocale: locales[0] ?? DEFAULT_LOCALE,
    regionCode: profile.regionCode,
    timeZoneID: profile.timeZoneID,
    currencyCode: profile.currencyCode,
    ...(city === undefined ? {} : { city }),
    visitMode,
    ...(serviceArea === undefined ? {} : { serviceArea }),
  };
}

export function parsePublicPage(raw: unknown): PublicProfile {
  const value = record(raw);
  const profile = record(value['profile']);
  text(profile['slug']);
  text(profile['displayName']);
  text(profile['timeZoneID']);
  text(profile['currencyCode']);
  text(profile['regionCode']);
  list(profile['locales']);
  list(profile['services']);
  list(profile['addOns']);
  list(profile['credentials']);
  const booking = record(profile['booking']);
  whole(booking['maxDaysAhead']);
  const key = record(profile['inboxKey']);
  text(key['keyId']);
  text(key['pub']);
  record(profile['policy']);
  const features = record(value['features']);
  const wire = profile as unknown as WireProfile;
  const { bio, legalNotice } = wire;
  const location = parseLocation(profile['location']);
  return {
    ...professionalLite(wire),
    ...(bio === undefined ? {} : { bio }),
    credentials: wire.credentials,
    services: wire.services,
    // D182: her order of the categories, when she set one.
    ...(wire.categoryOrder === undefined ? {} : { categoryOrder: wire.categoryOrder }),
    addOns: wire.addOns,
    rules: rulesFromText(wire.rulesText),
    policy: wire.policy,
    booking: wire.booking,
    ...(legalNotice === undefined ? {} : { legalNotice }),
    inboxKey: wire.inboxKey,
    ...(location === undefined ? {} : { location }),
    intakeAvailable: value['intakeAvailable'] === true,
    features: {
      whatsAppAutomation: features['whatsAppAutomation'] === true,
      smsCallingCodes: Array.isArray(features['smsCallingCodes']) ? (features['smsCallingCodes'] as unknown[]).filter((code): code is string => typeof code === 'string') : [],
    },
    serverTime: text(value['serverTime']),
  };
}

export function parseSlots(raw: unknown): SlotsResponse {
  const value = record(raw) as unknown as WireSlotsResponse;
  const days = list(value.days);
  const slots = days.flatMap((day) => list(record(day)['slots']).map(text)).sort();
  // `more` is absent when nothing is hidden (and from a server older than D56).
  const more = days
    .flatMap((day) => {
      const extra = record(day)['more'];
      return extra === undefined ? [] : list(extra).map(text);
    })
    .sort();
  return { slots, more, durationMinutes: whole(value.durationMinutes), timeZoneID: text(value.timeZoneID), paused: value.paused };
}

/** A hold that was not granted is an error for the page: it already knows how to show "that time was just taken". */
export function parseHold(raw: unknown): HoldResponse {
  const value = record(raw) as unknown as WireHoldResponse;
  switch (value.status) {
    case 'held':
      return { holdId: text(value.holdId), expiresAt: text(value.expiresAt) };
    case 'slotTaken':
      throw new ApiError('slotTaken', 200);
    case 'paused':
      throw new ApiError('paused', 200);
    default:
      return bad();
  }
}

export function parseOfferedHold(raw: unknown): OfferedHold {
  const value = record(raw);
  const guests = whole(value['guests']);
  return {
    serviceId: text(value['serviceId']),
    ...(value['optionIds'] === undefined ? {} : { optionIds: list(value['optionIds']).map(text) }),
    addOnIds: list(value['addOnIds']).map(text),
    guests: Math.min(guests, 2),
    startsAt: text(value['startsAt']),
    endsAt: text(value['endsAt']),
    expiresAt: text(value['expiresAt']),
  };
}

export function parseSendCode(raw: unknown): SendCodeResponse {
  const value = record(raw);
  return { resendAfterSeconds: whole(value['resendAfterSeconds']), ...(typeof value['expiresInSeconds'] === 'number' ? { expiresInSeconds: value['expiresInSeconds'] } : {}) };
}

export function parseProof(raw: unknown): string {
  return text(record(raw)['proof']);
}

export function parseBookingOutcome(raw: unknown): BookingOutcome {
  const value = record(raw);
  switch (text(value['status'])) {
    case 'confirmed':
    case 'pendingApproval': {
      text(value['manageToken']);
      text(value['bookingId']);
      text(value['startsAt']);
      text(value['endsAt']);
      text(value['serviceName']);
      const { atClientHome, ...rest } = value;
      return { ...(rest as unknown as BookedResult), ...homeFlag(atClientHome) };
    }
    case 'slotTaken':
      return { status: 'slotTaken', alternatives: list(value['alternatives']).map(text) };
    case 'paused':
      return {
        status: 'paused',
        ...(typeof value['pausedUntil'] === 'string' ? { pausedUntil: value['pausedUntil'] } : {}),
        ...(value['cause'] === 'noShows' ? { cause: 'noShows' as const } : {}),
      };
    default:
      return bad();
  }
}

export function parseGate(raw: unknown): BookingGate {
  const value = record(raw);
  if (typeof value['paused'] !== 'boolean') return bad();
  return { paused: value['paused'], ...(value['cause'] === 'noShows' ? { cause: 'noShows' as const } : {}) };
}

export function parseFound(raw: unknown): FoundBooking[] {
  return list(record(raw)['bookings']).map((item) => {
    const value = record(item);
    text(value['manageToken']);
    text(value['startsAt']);
    text(value['endsAt']);
    text(value['serviceName']);
    return value as unknown as FoundBooking;
  });
}

export function parseWireBooking(raw: unknown): WireBooking {
  const value = record(raw);
  text(value['bookingId']);
  text(value['status']);
  text(value['phase']);
  text(value['slug']);
  text(value['startsAt']);
  text(value['endsAt']);
  text(value['serverTime']);
  whole(value['durationMinutes']);
  whole(value['rescheduleCount']);
  record(value['service']);
  list(value['addOns']);
  record(value['professional']);
  record(value['policy']);
  record(value['actions']);
  text(record(value['client'])['name']);
  const { atClientHome, ...rest } = value;
  return { ...(rest as unknown as WireBooking), ...homeFlag(atClientHome) };
}

/** JOURNEY-15: the booking's policy with its no-show rule, which the server sends next to it, folded in. */
export function bookingPolicy(wire: WireBooking): PolicyValues {
  return { ...wire.policy, lateCancelCounts: wire.lateCancelCounts === true, noShowLimit: typeof wire.noShowLimit === 'number' ? wire.noShowLimit : null };
}

/** The booking with the professional's public profile beside it (one `getPublicPage` per token page). */
export function bookingView(wire: WireBooking, professional: ProfessionalLite): BookingView {
  // `lateCancelCounts` and `noShowLimit` ride along in `rest` unread: the pages read them inside `policy`.
  const { professional: header, rulesText, client, location: rawLocation, ...rest } = wire;
  const businessName = header.businessName ?? professional.businessName;
  // D116: her address is never shown for a home visit, even if a server sent one.
  const location = wire.atClientHome === true ? undefined : parseLocation(rawLocation);
  return {
    ...rest,
    policy: bookingPolicy(wire),
    ...(location === undefined ? {} : { location }),
    professional: { ...professional, ...(businessName === undefined ? {} : { businessName }) },
    client: { name: client.name, firstName: firstNameOf(client.name) },
    rules: rulesFromText(rulesText),
  };
}

export function parseConfirmed(raw: unknown): string {
  return text(record(raw)['clientConfirmedAt']);
}

export function parseLate(raw: unknown): LateResponse {
  const value = record(raw);
  return { lateByMinutes: whole(value['lateByMinutes']), reportedAt: text(value['reportedAt']) };
}

export function parseCancelled(raw: unknown): { isLateCancellation: boolean } {
  const value = record(raw);
  if (value['status'] !== 'cancelled') bad();
  return { isLateCancellation: value['isLateCancellation'] === true };
}

/** `slotTaken` becomes the error the reschedule screen already handles (it reloads the times). */
export function parseMoved(raw: unknown): MovedResponse {
  const value = record(raw);
  switch (text(value['status'])) {
    case 'moved':
      return { status: 'moved', startsAt: text(value['startsAt']), endsAt: text(value['endsAt']), rescheduleCount: whole(value['rescheduleCount']) };
    case 'slotTaken':
      throw new ApiError('slotTaken', 200);
    default:
      return bad();
  }
}

export function parseRequested(raw: unknown): void {
  const value = record(raw);
  switch (text(value['status'])) {
    case 'requested':
      return;
    case 'slotTaken':
      throw new ApiError('slotTaken', 200);
    default:
      return bad();
  }
}

export function parseWirePortal(raw: unknown): WirePortal {
  const value = record(raw);
  text(value['slug']);
  text(value['clientName']);
  record(value['professional']);
  list(value['upcoming']);
  list(value['past']);
  list(value['aftercare']);
  list(value['products']);
  return value as unknown as WirePortal;
}

export function portalView(wire: WirePortal, professional: ProfessionalLite): PortalView {
  const { professional: header, ...rest } = wire;
  return { ...rest, professional: { ...professional, displayName: header.displayName || professional.displayName }, clientFirstName: firstNameOf(wire.clientName) };
}

export function parseWireFormContext(raw: unknown): WireFormContext {
  const value = record(raw);
  text(value['bookingId']);
  const key = record(value['inboxKey']);
  text(key['keyId']);
  text(key['pub']);
  record(value['template']);
  // G7: a consent the page cannot read is left out; the health form still works without it.
  const { consent, ...rest } = value;
  let signed: PublicConsent | undefined;
  try {
    signed = consent === undefined ? undefined : parsePublicConsent(consent);
  } catch {
    signed = undefined;
  }
  return { ...rest, ...(signed === undefined ? {} : { consent: signed }) } as unknown as WireFormContext;
}

const QUESTION_KINDS: readonly QuestionKind[] = ['yesNo', 'choice', 'multiChoice', 'text'];

function localized(value: unknown): Record<string, string> | undefined {
  if (typeof value === 'string') return { [DEFAULT_LOCALE]: value };
  if (typeof value !== 'object' || value === null) return undefined;
  const out: Record<string, string> = {};
  for (const [locale, label] of Object.entries(value as Record<string, unknown>)) if (typeof label === 'string') out[locale] = label;
  return Object.keys(out).length === 0 ? undefined : out;
}

/**
 * The questions inside the opaque template (`template.questions`, or the template itself as a list). A question
 * names its kind as `kind` or `type`; one the page cannot show is left out rather than breaking the form.
 */
export function questionsOf(template: unknown): FormQuestion[] {
  const source = Array.isArray(template) ? template : (record(template)['questions'] ?? []);
  if (!Array.isArray(source)) return [];
  const out: FormQuestion[] = [];
  for (const item of source) {
    if (typeof item !== 'object' || item === null) continue;
    const value = item as Record<string, unknown>;
    const kind = typeof value['kind'] === 'string' ? value['kind'] : value['type'];
    const label = localized(value['label']);
    if (typeof value['key'] !== 'string' || typeof kind !== 'string' || !(QUESTION_KINDS as readonly string[]).includes(kind) || label === undefined) continue;
    const hint = localized(value['hint']);
    const options = Array.isArray(value['options'])
      ? (value['options'] as unknown[]).flatMap((option) => {
          if (typeof option !== 'object' || option === null) return [];
          const entry = option as Record<string, unknown>;
          const optionLabel = localized(entry['label']);
          return typeof entry['value'] === 'string' && optionLabel !== undefined ? [{ value: entry['value'], label: optionLabel }] : [];
        })
      : undefined;
    out.push({
      key: value['key'],
      kind: kind as QuestionKind,
      label,
      ...(hint === undefined ? {} : { hint }),
      ...(value['required'] === true ? { required: true } : {}),
      ...(value['asksDetails'] === true && kind === 'yesNo' ? { asksDetails: true } : {}),
      ...(options === undefined ? {} : { options }),
      ...(value['audience'] === 'adult' || value['audience'] === 'minor' ? { audience: value['audience'] } : {}),
    });
  }
  return out;
}

// MARK: - Form links (FORMS-B, forms-link-contract.md)

const PUBLIC_KINDS: readonly PublicFormQuestionKind[] = ['text', 'single', 'multiple', 'number', 'yesNo', 'photo', 'file', 'section', 'signature'];
const TEXT_INPUTS: readonly TextInput[] = ['long', 'date', 'phone', 'email'];

/** Words of a list the wire may carry (photo labels), without blanks, at most `most`. */
function words(raw: unknown, most: number): string[] {
  return (Array.isArray(raw) ? raw : []).filter((item): item is string => typeof item === 'string' && item.trim() !== '').slice(0, most);
}
const PHOTO_PURPOSES: readonly PhotoPurpose[] = ['before', 'progress', 'after'];

/** A count the request allows (1 to `most`), 1 when the wire says nothing usable. */
function requestCount(raw: unknown, most: number): number {
  return typeof raw === 'number' && Number.isInteger(raw) ? Math.min(Math.max(raw, 1), most) : 1;
}
/** The fixed option ids of a yes/no question (contract section 4); the page says Yes and No in the reader's language. */
export const YES_OPTION_ID = 'F0F00000-0000-4000-8000-000000000001';
export const NO_OPTION_ID = 'F0F00000-0000-4000-8000-000000000002';

function formOptions(raw: unknown): { id: string; text: string }[] {
  if (!Array.isArray(raw)) return [];
  return raw.flatMap((option) => {
    if (typeof option !== 'object' || option === null) return [];
    const entry = option as Record<string, unknown>;
    return typeof entry['id'] === 'string' && entry['id'] !== '' && typeof entry['text'] === 'string' ? [{ id: entry['id'], text: entry['text'] }] : [];
  });
}

/**
 * Her own form as the link publishes it. A question the page cannot show (a kind from a newer app, a choice with no
 * option) is left out rather than breaking the form; a yes/no always offers its two fixed ids.
 */
export function parsePublicForm(raw: unknown): PublicForm {
  const value = record(raw);
  const questions: PublicFormQuestion[] = [];
  for (const item of list(value['questions'])) {
    if (typeof item !== 'object' || item === null) continue;
    const entry = item as Record<string, unknown>;
    const kind = entry['kind'];
    if (typeof entry['id'] !== 'string' || typeof entry['text'] !== 'string' || entry['text'].trim() === '') continue;
    if (typeof kind !== 'string' || !(PUBLIC_KINDS as readonly string[]).includes(kind)) continue;
    const typed = kind as PublicFormQuestionKind;
    const given = formOptions(entry['options']);
    const options =
      typed === 'yesNo'
        ? [YES_OPTION_ID, NO_OPTION_ID].map((fixed) => ({ id: given.find((option) => option.id.toUpperCase() === fixed)?.id ?? fixed, text: '' }))
        : typed === 'single' || typed === 'multiple'
          ? given.filter((option) => option.text.trim() !== '')
          : [];
    if ((typed === 'single' || typed === 'multiple') && options.length === 0) continue;
    const base = { id: entry['id'], text: entry['text'], kind: typed, isRequired: entry['isRequired'] === true, options };
    if (typed === 'photo') {
      const photo = typeof entry['photo'] === 'object' && entry['photo'] !== null ? (entry['photo'] as Record<string, unknown>) : {};
      const purpose = PHOTO_PURPOSES.find((known) => known === photo['purpose']) ?? 'before';
      const details = typeof photo['details'] === 'string' && photo['details'].trim() !== '' ? photo['details'] : undefined;
      const count = requestCount(photo['count'], 6);
      const labels = words(photo['labels'], count);
      questions.push({ ...base, photo: { purpose, count, showsTips: photo['showsTips'] !== false, ...(details === undefined ? {} : { details }), ...(labels.length === 0 ? {} : { labels }) } });
    } else if (typed === 'file') {
      const file = typeof entry['file'] === 'object' && entry['file'] !== null ? (entry['file'] as Record<string, unknown>) : {};
      questions.push({ ...base, file: { count: requestCount(file['count'], 3) } });
    } else if (typed === 'section') {
      // A heading is never answered, so never required, whatever the wire says.
      const level = typeof entry['section'] === 'object' && entry['section'] !== null ? (entry['section'] as Record<string, unknown>)['level'] : 1;
      questions.push({ ...base, isRequired: false, section: { level: level === 2 ? 2 : 1 } });
    } else if (typed === 'text') {
      const input = TEXT_INPUTS.find((known) => known === entry['input']);
      questions.push(input === undefined ? base : { ...base, input });
    } else if ((typed === 'single' || typed === 'multiple' || typed === 'yesNo') && entry['asksDetails'] === true) {
      questions.push({ ...base, asksDetails: true });
    } else {
      questions.push(base);
    }
  }
  return {
    formID: text(value['formID']),
    version: whole(value['version']),
    title: text(value['title']),
    details: typeof value['details'] === 'string' ? value['details'] : '',
    questions,
  };
}

export function parseWireFormLink(raw: unknown): WireFormLinkContext {
  const value = record(raw);
  text(value['linkId']);
  text(value['slug']);
  text(value['expiresAt']);
  if (typeof value['answered'] !== 'boolean') bad();
  record(value['professional']);
  const key = record(value['inboxKey']);
  text(key['keyId']);
  text(key['pub']);
  const content = record(value['content']);
  if (content['kind'] === 'custom') record(content['form']);
  else if (content['kind'] === 'health') record(content['template']);
  else if (content['kind'] === 'consent') parsePublicConsent(content['consent']);
  else bad();
  if (value['visit'] !== undefined) {
    const visit = record(value['visit']);
    text(visit['startsAt']);
    text(visit['timeZone']);
  }
  return value as unknown as WireFormLinkContext;
}

/**
 * D188 (G): her consent as the link publishes it. Her words are kept exactly as sent (the hash is of those bytes);
 * a consent without words or a well-formed hash cannot be signed, so it is a server error page.
 */
export function parsePublicConsent(raw: unknown): PublicConsent {
  const value = record(raw);
  const words = value['text'];
  const hash = value['textHash'];
  const document = value['document'] === undefined ? undefined : parseConsentDocument(value['document']);
  if (typeof words !== 'string' || (words === '' && document === undefined) || typeof hash !== 'string' || !/^[0-9a-f]{64}$/.test(hash)) bad();
  const imageUse = value['imageUse'];
  if (imageUse !== undefined && (typeof imageUse !== 'string' || imageUse === '')) bad();
  return {
    consentID: text(value['consentID']),
    version: whole(value['version']),
    title: text(value['title']),
    text: words,
    textHash: hash,
    asksSelfie: value['asksSelfie'] === true,
    ...(imageUse === undefined ? {} : { imageUse }),
    // Initials ride only on a document (D227): without pages there is nothing to initial.
    ...(document !== undefined && value['asksInitials'] === true ? { asksInitials: true } : {}),
    ...(document === undefined ? {} : { document }),
  };
}

/** D227: one page of her document, a JPEG as base64; anything that is not one is a server error, never shown. */
export function parseConsentPage(raw: unknown): string {
  const value = record(raw);
  const data = value['data'];
  if (value['contentType'] !== 'image/jpeg' || typeof data !== 'string' || !data.startsWith('/9j/')) bad();
  return data;
}

/** D227: her document's pages, in order: each with the hash and the size the app drew it at. */
function parseConsentDocument(raw: unknown): ConsentDocument {
  const value = record(raw);
  const pages = value['pages'];
  if (!Array.isArray(pages) || pages.length === 0) bad();
  const fileName = value['fileName'];
  return {
    ...(typeof fileName === 'string' && fileName !== '' ? { fileName } : {}),
    pages: pages.map((item) => {
      const page = record(item);
      const sha256 = page['sha256'];
      if (typeof sha256 !== 'string' || !/^[0-9a-f]{64}$/.test(sha256)) bad();
      return { sha256, width: whole(page['width']), height: whole(page['height']) };
    }),
  };
}

/** The link's view: her profile from her page (languages, photo), the link's key, and the form it opens. */
export function formLinkView(wire: WireFormLinkContext, profile: ProfessionalLite): FormLinkContext {
  const header = wire.professional;
  return {
    linkId: wire.linkId,
    professional: { ...profile, displayName: header.displayName || profile.displayName, firstName: firstNameOf(header.displayName || profile.displayName) },
    inboxKey: wire.inboxKey,
    expiresAt: wire.expiresAt,
    answered: wire.answered,
    ...(wire.visit ? { visit: wire.visit } : {}),
    content:
      wire.content.kind === 'custom'
        ? { kind: 'custom', form: parsePublicForm(wire.content.form) }
        : wire.content.kind === 'consent'
          ? { kind: 'consent', consent: parsePublicConsent(wire.content.consent) }
          : { kind: 'health', formVersion: String(wire.content.formVersion), questions: questionsOf(wire.content.template) },
  };
}

/** Everything the sealed pages need: the booking (who, which visit), her profile (the key is on both), the form. */
export function formContext(booking: BookingView, form: WireFormContext | null, inboxKey: FormContext['inboxKey']): FormContext {
  return {
    professional: booking.professional,
    bookingId: booking.bookingId,
    client: { firstName: booking.client.firstName },
    inboxKey: form?.inboxKey ?? inboxKey,
    intake: {
      available: form !== null,
      completedWithin12Months: form?.intakeCompletedWithinMonths === true,
      formVersion: form === null ? '' : String(form.formVersion),
      questions: form === null ? [] : questionsOf(form.template),
    },
    // The skin check-in (Cl-5) is for after the visit: the server says when (RECORDS-TREATMENT-03); without its answer
    // (no health form published, or an older server) the booking's own phase decides the same way.
    checkIn: {
      available: form?.checkIn?.available ?? (booking.phase === 'past' && (booking.status === 'confirmed' || booking.status === 'completed')),
      serviceName: booking.service.name,
    },
    ...(form?.consent === undefined ? {} : { consent: form.consent }),
  };
}
