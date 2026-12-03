// The engine as each side runs it: everything loaded (iPhone) or one calling code at a time (web).
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import type { FixtureCase } from '../fixtures/types';
import { createEngine, type PhoneEngine } from '../src/engine';
import type { CodeData, PhoneData, PhoneIndex } from '../src/types';

const ROOT = resolve(fileURLToPath(import.meta.url), '../../../..');

export const data = JSON.parse(
  readFileSync(resolve(ROOT, 'BelloHub/Resources/Phone/phone-data.json'), 'utf8'),
) as PhoneData;
export const index: PhoneIndex = data.index;

export function codeData(code: string): CodeData {
  const found = data.codes[code];
  if (found === undefined) throw new Error(`no data for +${code}`);
  return found;
}

export function fullEngine(): PhoneEngine {
  const engine = createEngine(index);
  for (const [code, entry] of Object.entries(data.codes)) engine.addData(code, entry);
  return engine;
}

/** Starts with nothing and loads a code only when an answer asks for it, like the web page. */
export function lazily<T>(engine: PhoneEngine, ask: () => T, missing: (answer: T) => string | null | undefined): T {
  for (let turn = 0; turn < 6; turn += 1) {
    const answer = ask();
    const code = missing(answer);
    if (code === null || code === undefined) return answer;
    engine.addData(code, codeData(code));
  }
  throw new Error('the engine kept asking for data');
}

interface FixtureFile {
  readonly engine: string;
  readonly metadata: string;
  readonly rules: number;
  readonly cases: readonly (FixtureCase & { readonly metadata: string; readonly purpose: 'client' | 'business' })[];
}

export const fixtures = JSON.parse(
  readFileSync(resolve(ROOT, 'web/phone-engine/fixtures/phone-fixtures.json'), 'utf8'),
) as FixtureFile;

/** Every country's own example numbers: the national digits Google's metadata gives, mobile then fixed. */
export interface Example {
  readonly country: string;
  readonly code: string;
  readonly digits: string;
  readonly e164: string;
}

export const examples: readonly Example[] = Object.entries(data.codes).flatMap(([code, entry]) =>
  Object.entries(entry.examples).flatMap(([country, pair]) =>
    [...new Set(pair)]
      .filter((digits) => digits !== '')
      .map((digits) => ({ country, code, digits, e164: `+${code}${digits}` })),
  ),
);

/** '12|34' as the text and its selection. */
export function marked(text: string): { text: string; start: number; end: number } {
  const start = text.indexOf('|');
  const last = text.lastIndexOf('|');
  return { text: text.split('|').join(''), start, end: last === start ? start : last - 1 };
}
