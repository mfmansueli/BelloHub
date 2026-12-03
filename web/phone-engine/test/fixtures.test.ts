import { describe, expect, it } from 'vitest';

import type { AsYouTypeCase, EditingCase, EqualCase, ParseCase, StructureCase } from '../fixtures/types';
import { fixturesText } from '../scripts/build-fixtures';
import { createEngine, type PhoneEngine } from '../src/engine';
import { codeData, fixtures, fullEngine, index, lazily, marked } from './load';

type Row<T> = T & { readonly purpose: 'client' | 'business' };
const rows = <T>(...kinds: readonly string[]): readonly Row<T>[] =>
  fixtures.cases.filter((row) => kinds.includes(row.kind)) as unknown as readonly Row<T>[];

// Both ways to load the data must give every answer of the file (decision K).
interface Side {
  readonly name: string;
  parse(row: Row<ParseCase>): ReturnType<PhoneEngine['parse']>;
  same(row: Row<EqualCase>): string;
  edit(input: Parameters<PhoneEngine['edit']>[0]): ReturnType<PhoneEngine['edit']>;
  canonical(value: string): boolean;
}

const full = fullEngine();
const sides: readonly Side[] = [
  {
    name: 'all data',
    parse: (row) => full.parse(row.input, row.region, row.purpose),
    same: (row) => full.same(row.a[0], row.a[1], row.b[0], row.b[1], row.purpose),
    edit: (input) => full.edit(input),
    canonical: (value) => full.isCanonical(value),
  },
  {
    name: 'one calling code at a time',
    parse: (row) => {
      const engine = createEngine(index);
      return lazily(
        engine,
        () => engine.parse(row.input, row.region, row.purpose),
        (answer) => (!answer.ok && answer.reason === 'needsData' ? answer.callingCode : null),
      );
    },
    same: (row) => {
      const engine = createEngine(index);
      const load = (text: string, country: string | null): void => {
        lazily(
          engine,
          () => engine.parse(text, country, row.purpose),
          (answer) => (!answer.ok && answer.reason === 'needsData' ? answer.callingCode : null),
        );
      };
      load(...row.a);
      load(...row.b);
      return engine.same(row.a[0], row.a[1], row.b[0], row.b[1], row.purpose);
    },
    edit: (input) => {
      const engine = createEngine(index);
      return lazily(
        engine,
        () => engine.edit(input),
        (answer) => answer.needsData,
      );
    },
    canonical: (value) => createEngine(index).isCanonical(value),
  },
];

describe('the fixture file', () => {
  it('is what its rows say (npx tsx phone-engine/scripts/build-fixtures.ts)', () => {
    expect(JSON.parse(fixturesText())).toEqual(fixtures);
  });

  it('was written for this engine and this metadata', () => {
    expect(full.versions()).toEqual({ engine: fixtures.engine, metadata: fixtures.metadata, rules: fixtures.rules });
    expect(new Set(fixtures.cases.map((row) => row.metadata))).toEqual(new Set([fixtures.metadata]));
  });
});

describe.each(sides)('fixtures, $name', (side) => {
  it.each(rows<ParseCase>('identity', 'plan'))('$kind $id', (row) => {
    const answer = side.parse(row);
    if (!row.ok) {
      expect(answer).toMatchObject({ ok: false, ...(row.reason === undefined ? {} : { reason: row.reason }) });
      expect(answer).not.toHaveProperty('e164');
      return;
    }
    expect(answer).toMatchObject({
      ok: true,
      e164: row.e164,
      ...(row.country === undefined ? {} : { country: row.country }),
      ...(row.numberKind === undefined ? {} : { kind: row.numberKind }),
      ...(row.national === undefined ? {} : { national: row.national }),
      ...(row.international === undefined ? {} : { international: row.international }),
    });
  });

  it.each(rows<EqualCase>('equal'))('equal $id', (row) => {
    expect(side.same(row)).toBe(row.result);
  });

  it.each(rows<StructureCase>('structure'))('$id', (row) => {
    expect(side.canonical(row.value)).toBe(row.ok);
  });

  it.each(rows<AsYouTypeCase>('asYouType'))('asYouType $id', (row) => {
    for (const [typed, shown] of row.steps) {
      let text = '';
      for (const character of typed) {
        text = side.edit({
          text,
          start: text.length,
          end: text.length,
          replacement: character,
          action: 'insert',
          country: row.region,
          chosen: true,
        }).text;
      }
      expect(text).toBe(shown);
    }
  });

  it.each(rows<EditingCase>('editing'))('editing $id', (row) => {
    const before = marked(row.before);
    const whole = row.action === 'replaceAll' ? marked(row.replacement) : null;
    const answer = side.edit({
      text: before.text,
      start: whole?.start ?? before.start,
      end: whole?.end ?? before.end,
      replacement: whole?.text ?? row.replacement,
      action: row.action,
      country: row.country,
      chosen: row.chosen,
      suggested: row.suggested ?? null,
    });
    const after = marked(row.after);
    expect(answer).toMatchObject({
      ...after,
      country: row.countryAfter,
      chosen: row.chosenAfter,
      isInternational: row.isInternational,
    });
  });
});

describe('data that is not here yet (web)', () => {
  it('asks for the calling code and never says the number is bad', () => {
    const engine = createEngine(index);
    expect(engine.parse('06 12 34 56 78', 'FR', 'client')).toEqual({
      ok: false,
      reason: 'needsData',
      callingCode: '33',
    });
    expect(engine.parse('+33 6 12 34 56 78', 'BR', 'client')).toEqual({
      ok: false,
      reason: 'needsData',
      callingCode: '33',
    });
    engine.addData('33', codeData('33'));
    expect(engine.parse('06 12 34 56 78', 'FR', 'client').ok).toBe(true);
    // The 00 rule of France compares with the whole world, so it asks for the other country first (decision K).
    expect(engine.parse('0049 30 123456', 'FR', 'client')).toEqual({
      ok: false,
      reason: 'needsData',
      callingCode: '49',
    });
  });

  it('keeps the text while it waits', () => {
    const engine = createEngine(index);
    const answer = engine.edit({
      text: '',
      start: 0,
      end: 0,
      replacement: '11912345678',
      action: 'paste',
      country: 'BR',
      chosen: false,
    });
    expect(answer).toEqual({
      text: '11912345678',
      start: 11,
      end: 11,
      country: 'BR',
      chosen: false,
      isInternational: false,
      callingCode: '55',
      needsData: '55',
    });
  });

  it('shows a stored number in groups until its data is here', () => {
    const engine = createEngine(index);
    expect(engine.format('+5511912345678')).toMatchObject({
      callingCode: '55',
      international: '+55 119 123 456 78',
      needsData: '55',
    });
    engine.addData('55', codeData('55'));
    expect(engine.format('+5511912345678')).toMatchObject({ international: '+55 11 91234 5678', needsData: null });
  });
});
