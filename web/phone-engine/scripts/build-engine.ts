// Builds every copy of the telephone engine from one source (docs/plans/phone/engine-api.md): the iPhone bundle, data,
// the web's data files and index, the calling code lists, and the fixtures of the Swift and server tests.
//   npx tsx phone-engine/scripts/build-engine.ts          writes them
//   npx tsx phone-engine/scripts/build-engine.ts --check  fails when one differs or when a file is left over
// It uses the generator's function, never its command line: that one downloads the newest metadata.
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { buildSync } from 'esbuild';

import type { CodeData, CountryMetadata, PhoneData, PhoneIndex } from '../src/types';
import { ENGINE, METADATA, RULES } from '../src/versions';
import { FIXTURES_PATH, fixturesText } from './build-fixtures';

const ENGINE_DIR = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const WEB = resolve(ENGINE_DIR, '..');
const ROOT = resolve(WEB, '..');
const XML_SHA256 = '92ad96b290d62b0d391d49fc41f7c7b98d2bcb256f1ad4b555c5c32aef7c9e2d';

interface RawCountry {
  readonly examples?: Readonly<Record<string, string>>;
}

interface RawMetadata {
  readonly countries: Readonly<Record<string, RawCountry>>;
}

interface Minified {
  readonly version: number;
  readonly country_calling_codes: Readonly<Record<string, readonly string[]>>;
  readonly countries: Readonly<Record<string, CountryMetadata>>;
  readonly nonGeographic: Readonly<Record<string, CountryMetadata>>;
}

// The package has no types and its ES build has no extensions in its imports, so it is loaded the CommonJS way.
const generator = createRequire(import.meta.url)('libphonenumber-metadata-generator/index.commonjs.js') as Record<
  string,
  unknown
>;
const generate = (generator['generate'] ?? generator['default']) as (
  xml: string,
  options: object,
) => Promise<RawMetadata>;
const minify = createRequire(import.meta.url)('libphonenumber-metadata-generator/commonjs/minify.js') as {
  default: (raw: RawMetadata) => Minified;
};

const byNumber = (a: string, b: string): number => (a.padEnd(3, '0') < b.padEnd(3, '0') ? -1 : 1);

async function phoneData(): Promise<PhoneData> {
  const xml = readFileSync(join(ENGINE_DIR, `metadata/PhoneNumberMetadata-${METADATA}.xml`));
  const digest = createHash('sha256').update(xml).digest('hex');
  if (digest !== XML_SHA256) throw new Error(`the saved metadata is not the pinned one: ${digest}`);
  const installed = JSON.parse(readFileSync(join(WEB, 'node_modules/libphonenumber-js/package.json'), 'utf8')) as {
    version: string;
  };
  if (`libphonenumber-js ${installed.version}` !== ENGINE)
    throw new Error(`installed libphonenumber-js is ${installed.version}, the engine says ${ENGINE}`);

  // All types: a company or premium line must be told apart from a contact, and the two purposes need different ones.
  const minified = minify.default(await generate(xml.toString('utf8'), { withPhoneNumberTypes: true }));
  const raw = await generate(xml.toString('utf8'), { withPhoneNumberTypes: true, withPhoneNumberTypeExamples: true });

  const codes: Record<string, CodeData> = {};
  for (const code of Object.keys(minified.country_calling_codes).sort(byNumber)) {
    const list = minified.country_calling_codes[code] ?? [];
    codes[code] = {
      version: minified.version,
      country_calling_codes: { [code]: list },
      countries: Object.fromEntries(list.map((country) => [country, minified.countries[country] ?? []])),
      examples: Object.fromEntries(
        list.map((country) => [
          country,
          [
            raw.countries[country]?.examples?.['mobile'] ?? '',
            raw.countries[country]?.examples?.['fixed_line'] ?? '',
          ] as const,
        ]),
      ),
    };
  }
  const nonGeographic = Object.keys(minified.nonGeographic).sort();
  for (const code of nonGeographic) {
    codes[code] = {
      version: minified.version,
      country_calling_codes: {},
      countries: {},
      nonGeographic: { [code]: minified.nonGeographic[code] ?? [] },
      examples: {},
    };
  }
  const index: PhoneIndex = {
    codes: Object.fromEntries(
      Object.keys(minified.country_calling_codes)
        .sort(byNumber)
        .map((code) => [code, minified.country_calling_codes[code] ?? []]),
    ),
    nonGeographic,
  };
  return { versions: { engine: ENGINE, metadata: METADATA, rules: RULES }, index, codes };
}

function iphoneBundle(): string {
  const built = buildSync({
    entryPoints: [join(ENGINE_DIR, 'src/iphone.ts')],
    bundle: true,
    write: false,
    format: 'iife',
    globalName: 'BelloPhone',
    target: 'es2020',
    minify: true,
    charset: 'ascii',
    legalComments: 'none',
    absWorkingDir: WEB,
  });
  const code = built.outputFiles[0]?.text ?? '';
  if (/\beval\s*\(|new Function\b|\bfetch\s*\(|XMLHttpRequest/.test(code))
    throw new Error('the bundle has eval, new Function or a network call');
  const versions = `${ENGINE} (MIT), rules ${RULES}, metadata ${METADATA} (Apache 2.0)`;
  const note = 'Generated by scripts/sync-phone-engine.sh; licenses in phone-licenses.txt.';
  return `/* ${versions}. ${note} */\n${code}`;
}

/** `words` in lines of at most `width` characters. */
function wrapped(words: readonly string[], separator: string, indent: string, width: number): string {
  const lines: string[] = [];
  let line = '';
  for (const word of words) {
    const next = line === '' ? word : `${line}${separator}${word}`;
    if (indent.length + next.length + separator.length > width) {
      lines.push(indent + line + separator.trimEnd());
      line = word;
    } else line = next;
  }
  return [...lines, indent + line].join('\n');
}

function swiftCodes(index: PhoneIndex): string {
  const quoted = (codes: readonly string[]): string =>
    wrapped(
      codes.map((code) => `"${code}"`),
      ', ',
      '        ',
      118,
    );
  return `//
//  PhoneCallingCodes.swift
//  BelloHub
//
//  Generated by scripts/sync-phone-engine.sh from Google's metadata ${METADATA}. Do not edit.
//

import Foundation

/// Every assigned country calling code. A stored number or a link is checked against it without the engine.
enum PhoneCallingCodes {
    static let metadataVersion = "${METADATA}"

    static let geographic: Set<String> = [
${quoted(Object.keys(index.codes))}
    ]

    /// Assigned, but of no country: fine in a stored number or a link, refused in new input.
    static let nonGeographic: Set<String> = [
${quoted(index.nonGeographic)}
    ]
}
`;
}

/** Two TypeScript styles: the web's and the server's. */
function typescriptCodes(index: PhoneIndex): string {
  const quoted = (codes: readonly string[]): string =>
    wrapped(
      codes.map((code) => `'${code}'`),
      ', ',
      '  ',
      118,
    );
  return `// Generated by scripts/sync-phone-engine.sh from Google's metadata ${METADATA}. Do not edit.

export const CALLING_CODES_METADATA = '${METADATA}';

export const GEOGRAPHIC_CALLING_CODES: ReadonlySet<string> = new Set([
${quoted(Object.keys(index.codes))}
]);

/** Assigned, but of no country: fine in a stored number or a link, refused in new input. */
export const NON_GEOGRAPHIC_CALLING_CODES: ReadonlySet<string> = new Set([
${quoted(index.nonGeographic)}
]);
`;
}

function webIndex(index: PhoneIndex): string {
  const entries = Object.entries(index.codes).map(
    ([code, countries]) => `  '${code}': [${countries.map((country) => `'${country}'`).join(', ')}],`,
  );
  return `// Generated by scripts/sync-phone-engine.sh from Google's metadata ${METADATA}. Do not edit.
import type { PhoneIndex } from '../src/types';

/** Where the data files are served, one JSON per calling code. The path has the versions: a file never changes. */
export const PHONE_DATA_PATH = '/phone/${METADATA}-${RULES}/';

export const PHONE_INDEX: PhoneIndex = {
  codes: {
${entries.map((entry) => `  ${entry}`).join('\n')}
  },
  nonGeographic: [${index.nonGeographic.map((code) => `'${code}'`).join(', ')}],
};
`;
}

async function outputs(): Promise<Map<string, string>> {
  const data = await phoneData();
  const fixtures = fixturesText();
  const files = new Map<string, string>([
    [FIXTURES_PATH, fixtures],
    [join(ROOT, 'BelloHubTests/Resources/Phone/phone-fixtures.json'), fixtures],
    [join(ROOT, 'firebase/functions/test/fixtures/phone-fixtures.json'), fixtures],
    // ".txt" because Xcode's synchronized folder may try to compile a ".js" file; a text file is always copied.
    [join(ROOT, 'BelloHub/Resources/Phone/phone-engine.js.txt'), iphoneBundle()],
    [join(ROOT, 'BelloHub/Resources/Phone/phone-data.json'), `${JSON.stringify(data)}\n`],
    [join(ROOT, 'BelloHub/Resources/Phone/phone-licenses.txt'), readFileSync(join(ENGINE_DIR, 'NOTICE'), 'utf8')],
    [join(WEB, 'public/phone/licenses.txt'), readFileSync(join(ENGINE_DIR, 'NOTICE'), 'utf8')],
    [join(ROOT, 'BelloHub/Models/Phone/PhoneCallingCodes.swift'), swiftCodes(data.index)],
    [join(ENGINE_DIR, 'generated/callingCodes.generated.ts'), typescriptCodes(data.index)],
    [join(ROOT, 'firebase/functions/src/lib/callingCodes.generated.ts'), typescriptCodes(data.index)],
    [join(ENGINE_DIR, 'generated/phoneIndex.generated.ts'), webIndex(data.index)],
  ]);
  for (const [code, entry] of Object.entries(data.codes))
    files.set(join(WEB, `public/phone/${METADATA}-${RULES}/${code}.json`), JSON.stringify(entry));
  return files;
}

/** Files in the generated folders that nothing writes any more, such as the data of an older metadata. */
function leftovers(files: ReadonlyMap<string, string>): string[] {
  return [
    join(WEB, 'public/phone'),
    join(ROOT, 'BelloHub/Resources/Phone'),
    join(ROOT, 'BelloHubTests/Resources/Phone'),
    join(ENGINE_DIR, 'generated'),
  ]
    .filter((folder) => existsSync(folder))
    .flatMap((folder) =>
      readdirSync(folder, { recursive: true, withFileTypes: true })
        .filter((entry) => entry.isFile())
        .map((entry) => join(entry.parentPath, entry.name)),
    )
    .filter((path) => !files.has(path) && !path.endsWith('.DS_Store'));
}

const files = await outputs();
if (process.argv.includes('--check')) {
  const wrong = [...files]
    .filter(([path, text]) => !existsSync(path) || readFileSync(path, 'utf8') !== text)
    .map(([path]) => path);
  const problems = [...wrong, ...leftovers(files)].map((path) => relative(ROOT, path));
  if (problems.length > 0) {
    process.stderr.write(
      `error: the telephone engine's copies differ. Run scripts/sync-phone-engine.sh and commit.\n${problems
        .slice(0, 12)
        .map((path) => `    ${path}`)
        .join('\n')}\n`,
    );
    process.exit(1);
  }
  process.stdout.write(
    `telephone engine: ${files.size} copies match (${ENGINE}, metadata ${METADATA}, rules ${RULES})\n`,
  );
} else {
  for (const path of leftovers(files)) rmSync(path);
  for (const [path, text] of files) {
    mkdirSync(dirname(path), { recursive: true });
    writeFileSync(path, text);
  }
  process.stdout.write(
    `telephone engine: wrote ${files.size} files (${ENGINE}, metadata ${METADATA}, rules ${RULES})\n`,
  );
}
