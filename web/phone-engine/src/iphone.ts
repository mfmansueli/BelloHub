// What the app's JavaScriptCore sees: one global, `BelloPhone`, with text in and JSON out
// (docs/plans/phone/engine-api.md).
import { createEngine, type EditInput, type PhoneData, type PhoneEngine, type Purpose } from './engine';

let engine: PhoneEngine | null = null;

/** Gives the engine its data, once. Answers the versions, or null when the data is not the right one. */
export function load(json: string): string | null {
  try {
    const data = JSON.parse(json) as PhoneData;
    const made = createEngine(data.index);
    for (const [code, entry] of Object.entries(data.codes)) made.addData(code, entry);
    const versions = made.versions();
    if (versions.metadata !== data.versions.metadata || versions.rules !== data.versions.rules) return null;
    engine = made;
    return JSON.stringify(versions);
  } catch {
    return null;
  }
}

const ready = (ask: (made: PhoneEngine) => object | null): string | null =>
  engine === null ? null : JSON.stringify(ask(engine));

export const parse = (text: string, country: string | null, purpose: Purpose): string =>
  ready((made) => made.parse(text, country, purpose)) ?? '{"ok":false,"reason":"engineUnavailable"}';

export const same = (
  aText: string,
  aCountry: string | null,
  bText: string,
  bCountry: string | null,
  purpose: Purpose,
): string | null => engine?.same(aText, aCountry, bText, bCountry, purpose) ?? null;

export const format = (e164: string): string | null => ready((made) => made.format(e164));

export const edit = (
  text: string,
  start: number,
  end: number,
  replacement: string,
  action: EditInput['action'],
  country: string | null,
  chosen: boolean,
  suggested: string | null,
): string | null => ready((made) => made.edit({ text, start, end, replacement, action, country, chosen, suggested }));

export const countries = (): string | null => ready((made) => made.countries());

export const example = (country: string, line: 'mobile' | 'fixed'): string | null =>
  engine?.example(country, line) ?? null;

export const isCanonical = (text: string): boolean => engine?.isCanonical(text) ?? false;

export const versions = (): string | null => ready((made) => made.versions());
