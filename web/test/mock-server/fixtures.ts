// The professionals the mock API knows. Each slug is one scenario, so Playwright tests can run in parallel without
// touching each other's state: the slug picks the behavior (approval, pause, no-show limit, strict policy...).
// Profiles are the `PublicProfile` of API.md section 4, exactly as the app would publish them.

import type { InboxKey, PublicForm, PublicLocation, WireProfile } from '../../src/api/types';
import type { PolicyValues } from '../../src/lib/policy';
import { LOCALE_IDS } from '../../src/lib/locales';

export const DEFAULT_POLICY: PolicyValues = {
  freeWindowHours: 24,
  clientCanReschedule: true,
  maxReschedules: 2,
  afterWindowCancel: 'allow',
  afterWindowReschedule: 'request',
  askConfirmation: true,
  graceMinutes: 15,
};

/** The text her app would publish for each localization of a policy (the page only displays it, line by line). */
export function rulesFor(policy: PolicyValues): Record<string, string> {
  const en = [
    'After you book, a personal link arrives on WhatsApp. Use it any time to cancel or reschedule. No app or password.',
    `Free changes up to ${policy.freeWindowHours} hours before. ${policy.afterWindowCancel === 'allow' ? 'After that you can still cancel here, and Maria is told right away.' : 'After that, please message Maria.'}`,
    policy.clientCanReschedule ? 'You can reschedule up to 2 times.' : 'To reschedule, please message Maria.',
    'After 3 missed appointments without a message, Maria confirms your new bookings herself.',
  ];
  const pt = [
    'Depois de agendar, você recebe um link pessoal no WhatsApp. Use quando quiser para cancelar ou remarcar. Sem app e sem senha.',
    `Alterações sem custo até ${policy.freeWindowHours} horas antes. Depois disso, você ainda pode cancelar por aqui e a Maria é avisada na hora.`,
    'Você pode remarcar até 2 vezes.',
    'Após 3 faltas sem aviso, a Maria confirma seus novos agendamentos pessoalmente.',
  ];
  const ar = [
    'بعد الحجز يصلك رابط شخصي على واتساب. استخدمه في أي وقت للإلغاء أو إعادة الجدولة. بلا تطبيق وبلا كلمة مرور.',
    `التغييرات مجانية حتى ${policy.freeWindowHours} ساعة قبل الموعد. بعد ذلك يمكنك الإلغاء من هنا وتصل ماريا رسالة فورًا.`,
    'يمكنك إعادة الجدولة حتى مرتين.',
    'بعد 3 مواعيد فائتة دون إبلاغ، تؤكد ماريا حجوزاتك الجديدة بنفسها.',
  ];
  return { en: en.join('\n'), 'pt-BR': pt.join('\n'), ar: ar.join('\n') };
}

export const SEED_INBOX_LABEL = 'bellohub/mock/inbox-seed';

/**
 * FORMS-B: her own form as a form link publishes it (`PublicFormWire`), one question of every kind. Like the real one
 * it has no values, indicators, ranges or results: the page has nothing to score with. The yes/no ids are the fixed
 * ones, in upper case as the app writes them; the others are lower case (UUIDs in either case, contract section 4).
 */
export const CUSTOM_FORM: PublicForm = {
  formID: '6f1c2d3e-4b5a-4c6d-8e7f-90a1b2c3d4e5',
  version: 3,
  title: 'Skin follow-up',
  details: 'Your answers help prepare your next visit.',
  // Two parts (D224, W2a and W6a): her headings label the steps, and the review groups the answers by them.
  questions: [
    { id: 'a0b1c2d3-e4f5-4a6b-8c7d-8e9f0a1b2c3d', text: 'Your skin', kind: 'section', isRequired: false, options: [], section: { level: 1 } },
    {
      id: '0b9a8c7d-6e5f-4a3b-9c2d-1e0f2a3b4c5d',
      text: 'How has your skin felt during the day?',
      kind: 'single',
      isRequired: true,
      options: [
        { id: '11111111-1111-4111-8111-111111111111', text: 'Tight and flaky' },
        { id: '22222222-2222-4222-8222-222222222222', text: 'Oily by midday' },
        { id: '33333333-3333-4333-8333-333333333333', text: 'Comfortable' },
      ],
    },
    {
      id: '1c2d3e4f-5a6b-4c7d-8e9f-0a1b2c3d4e5f',
      text: 'Where does your skin feel driest?',
      kind: 'multiple',
      isRequired: false,
      options: [
        { id: '44444444-4444-4444-8444-444444444444', text: 'Forehead' },
        { id: '55555555-5555-4555-8555-555555555555', text: 'Cheeks' },
        { id: '66666666-6666-4666-8666-666666666666', text: 'Around the mouth' },
      ],
    },
    {
      id: '2d3e4f5a-6b7c-4d8e-9f0a-1b2c3d4e5f6a',
      text: 'Did a product sting or redden your skin in the last weeks?',
      kind: 'yesNo',
      isRequired: true,
      options: [
        { id: 'F0F00000-0000-4000-8000-000000000001', text: '' },
        { id: 'F0F00000-0000-4000-8000-000000000002', text: '' },
      ],
    },
    { id: 'b1c2d3e4-f5a6-4b7c-9d8e-9f0a1b2c3d4e', text: 'Habits', kind: 'section', isRequired: false, options: [], section: { level: 1 } },
    { id: '3e4f5a6b-7c8d-4e9f-8a1b-2c3d4e5f6a7b', text: 'How many hours a day are you in the sun?', kind: 'number', isRequired: false, options: [] },
    { id: '4f5a6b7c-8d9e-4f0a-9b2c-3d4e5f6a7b8c', text: 'Did you start a new product? Which one?', kind: 'text', isRequired: false, options: [] },
  ],
};

/**
 * D188: her own form with requests: a photo request (two, required, with tips), a file request (up to two, optional)
 * and a question in words, as the page gets it.
 */
export const REQUEST_FORM: PublicForm = {
  formID: '7a2b3c4d-5e6f-4a7b-8c9d-0e1f2a3b4c5d',
  version: 1,
  title: 'Before your peel',
  details: 'Photos help prepare your visit.',
  questions: [
    { id: '8b3c4d5e-6f7a-4b8c-9d0e-1f2a3b4c5d6e', text: 'Photos of your face', kind: 'photo', isRequired: true, options: [], photo: { purpose: 'before', count: 2, showsTips: true, details: 'From the front and from each side, in daylight' } },
    { id: '9c4d5e6f-7a8b-4c9d-8e1f-2a3b4c5d6e7f', text: 'Recent exams', kind: 'file', isRequired: false, options: [], file: { count: 2 } },
    { id: 'ad5e6f7a-8b9c-4d0e-9f2a-3b4c5d6e7f80', text: 'Anything we should know?', kind: 'text', isRequired: false, options: [] },
  ],
};

/** D223 (W5): her own form ending in a signature step, which opens the same signature screen as a consent. */
export const SIGNED_FORM: PublicForm = {
  formID: 'c3d4e5f6-a7b8-4c9d-8e0f-1a2b3c4d5e6f',
  version: 1,
  title: 'Treatment record',
  details: '',
  questions: [
    { id: 'd4e5f6a7-b8c9-4d0e-9f1a-2b3c4d5e6f7a', text: 'Anything we should know?', kind: 'text', isRequired: false, options: [] },
    { id: 'e5f6a7b8-c9d0-4e1f-8a2b-3c4d5e6f7a8b', text: 'I declare that the information above is true.', kind: 'signature', isRequired: true, options: [] },
  ],
};

/** D188 (G): one of her consents, her words as she wrote them; the mock adds the hash and whether a selfie is asked. */
export const CONSENT = {
  consentID: 'be6f7a8b-9c0d-4e1f-8a3b-4c5d6e7f8091',
  version: 2,
  title: 'Microneedling consent',
  text: 'I understand that microneedling can leave the skin red for two days.\n\nI will tell Maria about any medicine I take.',
} as const;

/**
 * D227: the same consent as her own document: two pages (the smallest JPEG there is, twice under different names),
 * initials on every page, and a separate image-use tick in her words.
 */
export const CONSENT_DOCUMENT = {
  fileName: 'termo-peeling.pdf',
  imageUse: 'I allow Maria to use photos of my treatment on her page.',
  pages: [
    '/9j/4AAQSkZJRgABAQEASABIAAD/2wBDAP//////////////////////////////////////////////////////////////////////////////////////wgALCAABAAEBAREA/8QAFBABAAAAAAAAAAAAAAAAAAAAAP/aAAgBAQABPxA=',
    '/9j/4AAQSkZJRgABAQEAYABgAAD/2wBDAP//////////////////////////////////////////////////////////////////////////////////////wgALCAABAAEBAREA/8QAFBABAAAAAAAAAAAAAAAAAAAAAP/aAAgBAQABPxA=',
  ],
} as const;

export interface Scenario {
  readonly slug: string;
  readonly profile: (inboxKey: InboxKey) => WireProfile;
  /** Phones that already are clients of this professional (so `requiresApproval` does not apply to them). */
  readonly knownClients: readonly string[];
  /** Phones that reached the no-show limit, with the action she chose. */
  /** Per phone: the no-show action at the limit, or `stopped` (she stopped online booking for that client by hand). */
  readonly noShow: Readonly<Record<string, 'approveNewBookings' | 'pauseOnline' | 'stopped'>>;
  /** Whether a first intake was already sealed within 12 months for this professional's bookings. */
  readonly intakeCompleted?: boolean;
  /** WhatsApp automation (D31) is on for this professional. */
  readonly whatsAppAutomation?: boolean;
  /** Whether she published a health form. */
  readonly intakeAvailable?: boolean;
  /** G7 (D200): her booking asks for her consent (`CONSENT`) right after the health form. */
  readonly asksConsent?: boolean;
  /** Where she works and who may see it (API.md 6.2): `confirmed` only through a confirmed booking, `public` also on the page. */
  readonly place?: { readonly location: PublicLocation; readonly visibility: 'confirmed' | 'public' };
}

export const PLACE: PublicLocation = {
  lines: ['Rua Augusta 1200, sala 4', 'São Paulo 01304-001'],
  directions: '2º andar, interfone 4',
  maps: {
    apple: 'https://maps.apple.com/?address=Rua%20Augusta%201200%2C%20sala%204%2C%20S%C3%A3o%20Paulo%2001304-001%2C%20Brazil',
    google: 'https://www.google.com/maps/search/?api=1&query=Rua%20Augusta%201200%2C%20sala%204%2C%20S%C3%A3o%20Paulo%2001304-001%2C%20Brazil',
  },
};

function base(slug: string, inboxKey: InboxKey, overrides: Partial<WireProfile> = {}, policy: PolicyValues = DEFAULT_POLICY): WireProfile {
  return {
    schemaVersion: 1,
    slug,
    displayName: 'Maria Beauty',
    businessName: 'Studio Maria',
    whatsappE164: '+5511912345678',
    locales: [...LOCALE_IDS],
    regionCode: 'BR',
    timeZoneID: 'America/Sao_Paulo',
    currencyCode: 'BRL',
    city: 'São Paulo',
    bio: 'Calm, careful facials for sensitive and reactive skin.\nBy appointment.',
    credentials: [
      { title: 'Aesthetics technical course', institution: 'Senac SP', year: 2019 },
      { title: 'Dermaplaning certification', year: 2022 },
      { title: 'Biosafety training', year: 2024 },
    ],
    services: [
      { id: 'glow', name: 'Glow Facial', durationMinutes: 60, price: { display: 'show', amount: 70 } },
      { id: 'brazilian', name: 'Brazilian Glow', durationMinutes: 90, price: { display: 'show', amount: 120 } },
      { id: 'deep', name: 'Deep Cleansing', durationMinutes: 75, price: { display: 'startingFrom', amount: 80 } },
      // D62-12: a patch test is information on the page, never a block.
      { id: 'p360', name: 'Protocol 360', durationMinutes: 120, price: { display: 'onRequest' }, patchTestHoursBefore: 48 },
    ],
    addOns: [
      { id: 'brow', name: 'Eyebrow tint', minutes: 15, priceText: '+ R$ 20' },
      { id: 'led', name: 'LED light', minutes: 15, priceText: '+ R$ 25' },
      { id: 'mask', name: 'Hand and arm massage', minutes: 10, priceText: '+ R$ 15' },
    ],
    booking: { acceptingBookings: true, requiresApproval: false, maxGuests: 2, maxDaysAhead: 60 },
    policy,
    rulesText: rulesFor(policy),
    inboxKey,
    updatedAt: '2026-10-01T12:00:00.000Z',
    ...overrides,
  };
}

/** WEB-1 / D109: her own photo as the app publishes it (a small square JPEG data URI, no metadata). */
export const PHOTO = 'data:image/jpeg;base64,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';

/** D119: a page with no business name, whose header is her name alone. */
function withoutBusinessName(profile: WireProfile): WireProfile {
  return Object.fromEntries(Object.entries(profile).filter(([key]) => key !== 'businessName')) as unknown as WireProfile;
}

function withoutWhatsApp(profile: WireProfile): WireProfile {
  return Object.fromEntries(Object.entries(profile).filter(([key]) => key !== 'whatsappE164')) as unknown as WireProfile;
}

/**
 * D182 to D184: a page with categories, options and packages. `blocks` decides how many categories it shows: 1 (no
 * titles), 2 (titles, all open) or 4 (Face, Body, Hair removal and Packages: closed, 3 services each).
 */
function catalog(blocks: 1 | 2 | 4): Pick<WireProfile, 'services' | 'addOns' | 'categoryOrder'> {
  const face = [
    { id: 'skin', name: 'Deep cleansing facial', category: 'Face', durationMinutes: 60, price: { display: 'show' as const, amount: 150 } },
    { id: 'hydra', name: 'Hydrating facial', category: 'Face', durationMinutes: 45, price: { display: 'show' as const, amount: 120 } },
    { id: 'micro', name: 'Microneedling', category: 'Face', durationMinutes: 60, price: { display: 'show' as const, amount: 350 } },
    { id: 'peel', name: 'Chemical peel', category: 'Face', durationMinutes: 50, price: { display: 'show' as const, amount: 180 } },
    { id: 'lift', name: 'Facial lifting', category: 'Face', durationMinutes: 40, price: { display: 'show' as const, amount: 90 } },
  ];
  const body = [
    {
      id: 'drain', name: 'Lymphatic drainage', category: 'Body', durationMinutes: 60, price: { display: 'startingFrom' as const, amount: 140 },
      options: [{ id: 'd60', name: '60 min', minutes: 60, price: 140 }, { id: 'd90', name: '90 min', minutes: 90, price: 190 }],
    },
    { id: 'model', name: 'Body sculpting massage', category: 'Body', durationMinutes: 50, price: { display: 'show' as const, amount: 150 } },
  ];
  const hair = [
    {
      id: 'laser', name: 'Laser hair removal', category: 'Hair removal', durationMinutes: 10, price: { display: 'startingFrom' as const, amount: 40 },
      optionChoice: 'oneOrMore' as const,
      options: [
        { id: 'underarm', name: 'Underarm', minutes: 15, price: 60 },
        { id: 'lip', name: 'Upper lip', minutes: 10, price: 40 },
        { id: 'legs', name: 'Full legs', minutes: 50, price: 220 },
      ],
    },
  ];
  const packages = [
    {
      id: 'drain10', name: 'Lymphatic drainage', category: 'Body', durationMinutes: 60, price: { display: 'show' as const, amount: 1200 },
      kind: 'package' as const, package: { serviceId: 'drain', sessions: 10, intervalWeeks: 1 },
    },
    {
      id: 'skin4', name: 'Deep cleansing facial', durationMinutes: 60, price: { display: 'startingFrom' as const, amount: 480 },
      kind: 'package' as const, package: { serviceId: 'skin', sessions: 4, intervalWeeks: 4 },
    },
    {
      id: 'laser6', name: 'Laser hair removal', durationMinutes: 10, price: { display: 'onRequest' as const },
      kind: 'package' as const, package: { serviceId: 'laser', sessions: 6, intervalWeeks: 5 },
    },
  ];
  const addOns = [
    { id: 'mask', name: 'Calming mask', minutes: 15, priceText: '+ R$ 30', showsWithCategories: ['face'] },
    { id: 'gel', name: 'Cooling gel', minutes: 5, showsWithServiceIDs: ['laser'] },
    { id: 'tea', name: 'Herbal tea', minutes: 5 },
  ];
  if (blocks === 1) return { services: [...body, ...hair.map((service) => ({ ...service, category: 'Body' }))], addOns };
  if (blocks === 2) return { services: [...face.slice(0, 3), ...hair], addOns, categoryOrder: ['Hair removal', 'Face'] };
  return { services: [...face, ...body, ...hair, ...packages], addOns, categoryOrder: ['Face', 'Body', 'Hair removal'] };
}

export function scenarios(): Scenario[] {
  const known = ['+551123456789'];
  return [
    // D182 to D184: the same page with one, two and four blocks of services.
    { slug: 'maria-blocks1', profile: (key) => base('maria-blocks1', key, catalog(1)), knownClients: known, noShow: {} },
    { slug: 'maria-blocks2', profile: (key) => base('maria-blocks2', key, catalog(2)), knownClients: known, noShow: {} },
    { slug: 'maria-blocks4', profile: (key) => base('maria-blocks4', key, catalog(4)), knownClients: known, noShow: {} },
    { slug: 'maria', profile: (key) => base('maria', key), knownClients: known, noShow: {} },
    { slug: 'maria-consent', profile: (key) => base('maria-consent', key), knownClients: known, noShow: {}, asksConsent: true },
    { slug: 'maria-place', profile: (key) => base('maria-place', key), knownClients: known, noShow: {}, place: { location: PLACE, visibility: 'confirmed' } },
    { slug: 'maria-photo', profile: (key) => base('maria-photo', key, { photo: PHOTO }), knownClients: known, noShow: {} },
    // D119: the header order with and without a business name, and with long names that must wrap.
    { slug: 'maria-solo', profile: (key) => withoutBusinessName(base('maria-solo', key)), knownClients: known, noShow: {} },
    {
      slug: 'maria-long',
      profile: (key) =>
        base('maria-long', key, {
          displayName: 'Maria Aparecida Konstantinopoulou-Schwarzenegger',
          businessName: 'Kosmetikstudio Schönheitsbehandlungsoase Rheinland-Pfalz',
        }),
      knownClients: known,
      noShow: {},
    },
    // D108 / D109: from eight services Bk-2 offers a search.
    {
      slug: 'maria-many',
      profile: (key) => base('maria-many', key, {
        services: [
          ...base('maria-many', key).services,
          { id: 'laser', name: 'Depilação a laser', durationMinutes: 30, price: { display: 'show', amount: 90 } },
          { id: 'brows', name: 'Design de sobrancelhas', durationMinutes: 45, price: { display: 'show', amount: 60 } },
          { id: 'skin', name: 'Limpeza de pele', durationMinutes: 60, price: { display: 'show', amount: 110 } },
          { id: 'peel', name: 'Peeling químico', durationMinutes: 50, price: { display: 'show', amount: 150 } },
        ],
      }),
      knownClients: known,
      noShow: {},
    },
    {
      slug: 'maria-place-public',
      profile: (key) => base('maria-place-public', key, { location: PLACE }),
      knownClients: known,
      noShow: {},
      place: { location: PLACE, visibility: 'public' },
    },
    {
      slug: 'maria-approval',
      profile: (key) => base('maria-approval', key, { booking: { acceptingBookings: true, requiresApproval: true, maxGuests: 1, maxDaysAhead: 60 } }),
      knownClients: known,
      noShow: {},
    },
    {
      slug: 'maria-noshow',
      profile: (key) => base('maria-noshow', key),
      knownClients: known,
      noShow: { '+5511961234567': 'approveNewBookings', '+551131234567': 'pauseOnline', '+5555991234567': 'stopped' },
    },
    {
      // WEB-19: a page with nothing to book online yet.
      slug: 'maria-noservices',
      profile: (key) => base('maria-noservices', key, { services: [], addOns: [] }),
      knownClients: known,
      noShow: {},
    },
    {
      slug: 'maria-paused',
      profile: (key) => base('maria-paused', key, { booking: { acceptingBookings: false, pausedUntil: '2026-12-12T12:00:00.000Z', requiresApproval: false, maxGuests: 0, maxDaysAhead: 60 } }),
      knownClients: known,
      noShow: {},
    },
    {
      slug: 'maria-auto',
      profile: (key) => base('maria-auto', key),
      knownClients: known,
      noShow: {},
      whatsAppAutomation: true,
    },
    {
      slug: 'maria-strict',
      profile: (key) => base('maria-strict', key, {}, { ...DEFAULT_POLICY, clientCanReschedule: false, afterWindowCancel: 'message', afterWindowReschedule: 'message' }),
      knownClients: known,
      noShow: {},
    },
    {
      slug: 'maria-lisbon',
      profile: (key) =>
        base('maria-lisbon', key, {
          regionCode: 'PT',
          timeZoneID: 'Europe/Lisbon',
          currencyCode: 'EUR',
          city: 'Lisboa',
          locales: ['pt-PT', 'en'],
          whatsappE164: '+351912345678',
        }),
      knownClients: known,
      noShow: {},
    },
    {
      slug: 'maria-riyadh',
      profile: (key) =>
        base('maria-riyadh', key, {
          regionCode: 'SA',
          timeZoneID: 'Asia/Riyadh',
          currencyCode: 'SAR',
          city: 'الرياض',
          locales: ['ar', 'en'],
          whatsappE164: '+966512345678',
        }),
      knownClients: known,
      noShow: {},
    },
    {
      // No public WhatsApp number: "I didn't get the code" offers no WhatsApp way (API.md 5.8 `whatsapp`).
      slug: 'maria-nowa',
      profile: (key) => withoutWhatsApp(base('maria-nowa', key)),
      knownClients: known,
      noShow: {},
    },
    {
      // D62-1: paused and with no number for messages: the page says so calmly instead of a dead button.
      slug: 'maria-paused-nowa',
      profile: (key) =>
        withoutWhatsApp(base('maria-paused-nowa', key, { booking: { acceptingBookings: false, requiresApproval: false, maxGuests: 0, maxDaysAhead: 60 } })),
      knownClients: known,
      noShow: {},
    },
    {
      // D62-1: changes go through her, and she has no number for messages: no inert row with a chevron.
      slug: 'maria-strict-nowa',
      profile: (key) =>
        withoutWhatsApp(base('maria-strict-nowa', key, {}, { ...DEFAULT_POLICY, clientCanReschedule: false, afterWindowCancel: 'message', afterWindowReschedule: 'message' })),
      knownClients: known,
      noShow: {},
    },
    // D116, home visits: one page per mode. `maria` itself is a page from before D116 (no visitMode: a studio).
    { slug: 'maria-studio', profile: (key) => base('maria-studio', key, { visitMode: 'studio' }), knownClients: known, noShow: {} },
    {
      slug: 'maria-home',
      profile: (key) => base('maria-home', key, { visitMode: 'clientHomes', serviceArea: 'Zona Sul e Centro' }),
      knownClients: known,
      noShow: {},
      // Even with her address public, a home visit never shows it.
      place: { location: PLACE, visibility: 'public' },
    },
    {
      slug: 'maria-both',
      profile: (key) => base('maria-both', key, { visitMode: 'both', serviceArea: 'Zona Sul', location: PLACE }),
      knownClients: known,
      noShow: {},
      place: { location: PLACE, visibility: 'public' },
    },
    {
      slug: 'maria-both-approval',
      profile: (key) => base('maria-both-approval', key, { visitMode: 'both', booking: { acceptingBookings: true, requiresApproval: true, maxGuests: 1, maxDaysAhead: 60 } }),
      knownClients: known,
      noShow: {},
    },
    { slug: 'maria-both-nowa', profile: (key) => withoutWhatsApp(base('maria-both-nowa', key, { visitMode: 'both' })), knownClients: known, noShow: {} },
    {
      slug: 'maria-done',
      profile: (key) => base('maria-done', key),
      knownClients: known,
      noShow: {},
      intakeCompleted: true,
    },
  ];
}
