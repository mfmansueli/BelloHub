// Writes fixtures/phone-fixtures.json, the one file the web, Swift and server tests read.
// It never asks the engine: the expected answers are written by hand or come from Google's own example numbers.
import { writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { editingRows } from '../fixtures/rows/editing';
import { identityRows } from '../fixtures/rows/identity';
import { marketRows } from '../fixtures/rows/markets';
import { equalRows, maskRows, structureRows } from '../fixtures/rows/others';
import { planRows } from '../fixtures/rows/plans';
import { prefixRows } from '../fixtures/rows/prefixes';
import type { FixtureCase } from '../fixtures/types';
import { ENGINE, METADATA, RULES } from '../src/versions';

export const FIXTURES_PATH = resolve(fileURLToPath(import.meta.url), '../../fixtures/phone-fixtures.json');

export function fixturesText(): string {
  const cases: FixtureCase[] = [
    ...identityRows,
    ...prefixRows,
    ...planRows,
    ...marketRows,
    ...equalRows,
    ...structureRows,
    ...maskRows,
    ...editingRows,
  ];
  const seen = new Set<string>();
  for (const { id } of cases) {
    if (seen.has(id)) throw new Error(`two fixtures are called ${id}`);
    seen.add(id);
  }
  // Every row says its purpose and the metadata it was written for, so an update shows which rows it touches.
  const lines = cases.map((row) => JSON.stringify({ purpose: 'client', metadata: METADATA, ...row }));
  const versions = `"engine":${JSON.stringify(ENGINE)},"metadata":${JSON.stringify(METADATA)},"rules":${RULES}`;
  return `{${versions},"cases":[\n${lines.join(',\n')}\n]}\n`;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) writeFileSync(FIXTURES_PATH, fixturesText());
