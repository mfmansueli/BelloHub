import { readFileSync, readdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { HttpsError } from 'firebase-functions/v2/https';
import { describe, expect, it } from 'vitest';

import { USE_CASE_NAMES, USE_CASES } from '../../src/app/registry.js';
import { SMS_CALLING_CODES, SMS_REGIONS } from '../../src/config/smsRegions.js';
import { FUNCTIONS_REGION } from '../../src/config/region.js';
import { E164, NewPhone, PHONE_MAX_DIGITS, PHONE_MIN_DIGITS } from '../../src/contracts/common.js';
import { buildSchemas } from '../../src/contracts/schemas.js';
import { invalidFields } from '../../src/http/invoke.js';
import { CALLING_CODES_METADATA, GEOGRAPHIC_CALLING_CODES, NON_GEOGRAPHIC_CALLING_CODES } from '../../src/lib/callingCodes.generated.js';
import { ERROR_CODES, ERROR_STATUS } from '../../src/lib/errors.js';

// The contract is API.md plus the schemas: the web app and the iOS repository code against them, so a function that is
// not documented, a documented function that does not exist, or a stale schema file is a bug found here.

const root = fileURLToPath(new URL('../../', import.meta.url));
const read = (relative: string): string => readFileSync(`${root}${relative}`, 'utf8');
const api = read('API.md');
const index = read('src/index.ts');

const NOT_CALLABLE = ['onBookingWritten', 'onInboxItemCreated', 'cleanupJob', 'sendReminders', 'appStoreNotifications'];
// SEC-13 (D266): getIcs is gone, the web builds the calendar file in the browser; no plain HTTP function is left but Apple's webhook.
const PLAIN_HTTP: string[] = [];

function backticked(line: string): string[] {
  return [...line.matchAll(/`(\w+)`/g)].map((match) => match[1] ?? '');
}

function documentedFunctions(): string[] {
  return backticked(api.slice(api.indexOf('## 11. Function index')));
}

describe('API.md and the code list the same functions', () => {
  it('documents every callable, the plain HTTP function, the triggers, jobs and webhook', () => {
    const documented = new Set(documentedFunctions());
    const expected = [...USE_CASE_NAMES, ...PLAIN_HTTP, ...NOT_CALLABLE];

    expect([...documented].sort()).toEqual([...expected].sort());
  });

  it('exports exactly those functions from index.ts, with the same names', () => {
    const exported = [...index.matchAll(/^export const (\w+) =/gm)].map((match) => match[1] ?? '');

    expect([...exported].sort()).toEqual([...USE_CASE_NAMES, ...PLAIN_HTTP, ...NOT_CALLABLE].sort());
  });

  it('describes every callable in the body of the document, not only in the index', () => {
    for (const name of USE_CASE_NAMES) {
      const mentions = api.match(new RegExp(`\\b${name}\\b`, 'g'))?.length ?? 0;
      expect(mentions, `${name} appears in API.md`).toBeGreaterThanOrEqual(2);
    }
  });

  it('has a unique name and a schema pair for every use case', () => {
    expect(new Set(USE_CASE_NAMES).size).toBe(USE_CASE_NAMES.length);
    for (const useCase of USE_CASES) {
      expect(useCase.name).toMatch(/^[a-z][A-Za-z]+$/);
      expect(['public', 'token', 'owner']).toContain(useCase.access);
    }
  });

  it('files each use case in the folder of its access level', () => {
    const folders: Record<string, string[]> = {
      owner: readdirSync(`${root}src/owner`).map((file) => file.replace('.ts', '')),
      token: readdirSync(`${root}src/token`).map((file) => file.replace('.ts', '')),
      public: readdirSync(`${root}src/public`).map((file) => file.replace('.ts', ''))
    };
    for (const useCase of USE_CASES) {
      const folder = useCase.access === 'owner' ? 'owner' : folders.token?.includes(useCase.name) ? 'token' : 'public';
      expect(folders[folder], useCase.name).toContain(useCase.name);
    }
  });
});

describe('the committed JSON schemas', () => {
  it('are up to date with the zod schemas (run npm run gen:schemas)', () => {
    const committed = JSON.parse(read('contracts/schemas.json')) as unknown;

    expect(committed).toEqual(JSON.parse(JSON.stringify(buildSchemas())));
  });

  it('forbid unknown fields in every request', () => {
    const schemas = buildSchemas();
    for (const [name, schema] of Object.entries(schemas)) {
      const input = schema.input as { type?: string; additionalProperties?: unknown };
      expect(input.type, name).toBe('object');
      expect(input.additionalProperties, name).toBe(false);
    }
  });
});

describe('error codes', () => {
  it('map to the HTTP status the SDK really sends', () => {
    for (const code of ERROR_CODES) {
      const mapped = ERROR_STATUS[code];
      const error = new HttpsError(mapped.status as ConstructorParameters<typeof HttpsError>[0], code);
      expect(error.httpErrorCode.status, code).toBe(mapped.http);
    }
  });

  it('are all explained in API.md with the same HTTP status', () => {
    const table = api.slice(api.indexOf('## 3. Error codes'), api.indexOf('## 4. Conventions'));
    for (const code of ERROR_CODES) {
      const row = table.split('\n').find((line) => line.startsWith(`| \`${code}\` |`));
      expect(row, `${code} has a row`).toBeDefined();
      expect(row, code).toContain(`| ${ERROR_STATUS[code].http} |`);
    }
  });
});

describe('configuration kept in step with the repository', () => {
  it('uses the Functions region of firebase/config/<env>.json in every environment', () => {
    for (const env of ['dev', 'staging', 'prod']) {
      const config = JSON.parse(readFileSync(`${root}../config/${env}.json`, 'utf8')) as { FUNCTIONS_REGION: string; DATA_REGION: string };
      expect(config.FUNCTIONS_REGION, env).toBe(FUNCTIONS_REGION);
      expect(config.DATA_REGION, env).toBe('eu');
    }
  });

  it('allows SMS only for the countries of regions.json (D37)', () => {
    const regions = JSON.parse(readFileSync(`${root}../../BelloHub/Resources/Regions/regions.json`, 'utf8')) as { code: string; callingCode: string }[];

    expect([...SMS_REGIONS].sort((a, b) => a.code.localeCompare(b.code))).toEqual([...regions.map(({ code, callingCode }) => ({ code, callingCode }))].sort((a, b) => a.code.localeCompare(b.code)));
    expect(new Set(SMS_CALLING_CODES).size).toBe(SMS_CALLING_CODES.length);
  });
});

// MARK: - Phone numbers (P5.1, P5.8d, P7.4): the shape and the country code, never a number plan.

interface PhoneFixture {
  id: string;
  kind: string;
  purpose: string;
  value?: string;
  ok?: boolean;
  e164?: string;
}

const fixtures = JSON.parse(read('test/fixtures/phone-fixtures.json')) as { metadata: string; cases: PhoneFixture[] };
const accepts = (schema: typeof E164, value: unknown): boolean => schema.safeParse(value).success;

/** Every place of a request that takes a phone, as `function path`, found by the pattern of the schema. */
function phoneInputs(): string[] {
  const length = `{${PHONE_MIN_DIGITS - 1},${PHONE_MAX_DIGITS - 1}}`;
  const found: string[] = [];
  const walk = (name: string, node: unknown, path: string[]): void => {
    if (typeof node !== 'object' || node === null) return;
    const schema = node as { pattern?: string; properties?: Record<string, unknown>; items?: unknown };
    if (schema.pattern?.includes(length)) found.push(`${name} ${path.join('.')}`);
    for (const [key, child] of Object.entries(schema.properties ?? {})) walk(name, child, [...path, key]);
    if (schema.items !== undefined) walk(name, schema.items, [...path, '0']);
  };
  for (const [name, schema] of Object.entries(buildSchemas())) walk(name, schema.input, []);
  return found.sort();
}

/** Whether the function takes `phone` at `path`: the rest of the request is missing on purpose. */
function takes(input: string, phone: unknown): boolean {
  const [name = '', path = ''] = input.split(' ');
  const useCase = USE_CASES.find((candidate) => candidate.name === name);
  if (useCase === undefined) throw new Error(`no function ${name}`);
  const request = path.split('.').reduceRight<unknown>((inner, key) => (key === '0' ? [inner] : { [key]: inner }), phone);
  const parsed = useCase.input.safeParse(request);
  return parsed.success || !invalidFields(parsed.error).includes(path);
}

const NEW_PHONE_INPUTS = ['confirmPresence client.phone', 'createBooking client.phone', 'joinWaitlist phone'];

describe('phone numbers', () => {
  const structure = fixtures.cases.filter((row) => row.kind === 'structure');

  it('take the shared fixtures of the shape: new numbers only with the code of a country', () => {
    expect(structure.length).toBeGreaterThan(20);
    for (const { id, value = '', ok } of structure) {
      const longEnough = value.length > PHONE_MIN_DIGITS;
      const ofNoCountry = [...NON_GEOGRAPHIC_CALLING_CODES].some((code) => value.startsWith(`+${code}`));
      expect(accepts(NewPhone, value), id.slice(0, 40)).toBe(ok === true && longEnough && !ofNoCountry);
      if (ok === true && longEnough) expect(accepts(E164, value), id).toBe(true);
    }
  });

  it('take every number the app and the page read from a client, byte for byte', () => {
    const readNumbers = fixtures.cases.flatMap((row) => (row.purpose === 'client' && row.e164 !== undefined ? [row.e164] : []));
    expect(readNumbers.length).toBeGreaterThan(200);
    for (const e164 of readNumbers) {
      if (e164.length > PHONE_MIN_DIGITS) expect(NewPhone.parse(e164)).toBe(e164);
    }
  });

  it('keep zeros and the plus: the answer is the same text', () => {
    for (const value of ['+390612345678', '+5511900000000', '+12025550100']) expect(NewPhone.parse(value)).toBe(value);
  });

  it('refuse text that is not a plain number, and a number written as a JSON number', () => {
    const bad: unknown[] = [
      5511987654321, 5.5e12, null, true, {}, ['+5511987654321'], '', '+', '5511987654321', '005511987654321',
      '+55 11 98765-4321', '+5511987654321 ', ' +5511987654321', '+5511987654321\n', '+5511987654321\u{0}',
      '\u{FF0B}5511987654321', '+\u{665}\u{665}\u{661}\u{661}\u{669}\u{668}\u{667}\u{666}\u{665}', '\u{2066}+5511987654321\u{2069}',
      '++5511987654321', '+5511987654321;ext=9', '+5511987654321,9', 'tel:+5511987654321', '+55119CALLME', '+5.5e12',
      '+0123456789', '+99912345678', '+2101234567', '+80012345678', '+87012345678', '+97912345678',
      `+55${'1'.repeat(PHONE_MAX_DIGITS - 1)}`, `+55${'1'.repeat(100_000)}`
    ];
    for (const value of bad) expect(accepts(NewPhone, value), JSON.stringify(value).slice(0, 40)).toBe(false);
  });

  it('refuse emergency and short numbers by their length', () => {
    for (const value of ['112', '+112', '+911', '+55190', '+55192', '+351112', '+431110', '+44999']) expect(accepts(NewPhone, value), value).toBe(false);
  });

  it('are new data in exactly these requests; any other phone input keeps the shape of a stored number', () => {
    const inputs = phoneInputs();
    expect(inputs).toEqual([
      ...NEW_PHONE_INPUTS,
      'createPagePreview profile.whatsappE164',
      'deleteClientServerData phone',
      'findBookings phone',
      'markNoShow phone',
      'publishPortal content.rebook.client.phone',
      'publishProfile profile.whatsappE164',
      'registerManualBooking client.phone',
      'reserveRegistration phone',
      'reserveRegistrations clients.0.phone',
      'setOnlineBookingStopped phone'
    ].sort());
    for (const input of inputs) {
      const isNew = NEW_PHONE_INPUTS.includes(input);
      for (const old of ['+99912345678', '+80012345678']) expect(takes(input, old), `${input} ${old}`).toBe(!isNew);
      for (const good of ['+5511987654321', '+390612345678']) expect(takes(input, good), `${input} ${good}`).toBe(true);
      for (const bad of ['+0123456789', '11 98765-4321', 5511987654321]) expect(takes(input, bad), `${input} ${bad}`).toBe(false);
    }
  });

  it('never travel with a data request: what is sealed is all the server gets (D157)', () => {
    const functions = phoneInputs().map((input) => input.split(' ')[0]);
    for (const name of ['submitSealed', 'getFormContext', 'getFormLinkContext', 'getMailboxItem']) expect(functions).not.toContain(name);
  });

  it('use the calling codes of the telephone engine', () => {
    const data = JSON.parse(readFileSync(`${root}../../BelloHub/Resources/Phone/phone-data.json`, 'utf8')) as {
      versions: { metadata: string };
      index: { codes: Record<string, unknown>; nonGeographic: string[] };
    };
    expect([...GEOGRAPHIC_CALLING_CODES].sort()).toEqual(Object.keys(data.index.codes).sort());
    expect([...NON_GEOGRAPHIC_CALLING_CODES].sort()).toEqual([...data.index.nonGeographic].sort());
    expect([CALLING_CODES_METADATA, fixtures.metadata]).toEqual([data.versions.metadata, data.versions.metadata]);
  });
});
