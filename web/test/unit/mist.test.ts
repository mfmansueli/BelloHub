// D164: the mist of the page is the app's (colors, paths, speed), it rests after 60 seconds, it never moves with Reduce
// Motion, and text reads on every color it can make (the numbers are in scripts/check-contrast.ts).
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { describe, expect, it } from 'vitest';

import { cloudGradient, cloudPlace, everyMix, mixed, readMist, type Mode } from '../../scripts/lib/mist';
import { contrastRatio, parseColors, readToken } from '../../scripts/lib/swift-tokens';

const css = readFileSync(fileURLToPath(new URL('../../src/styles/components.css', import.meta.url)), 'utf8');
const palette = parseColors(readToken('Palette.swift'));
const mist = readMist();
const token = (name: string, mode: Mode): string => {
  const found = palette.find((candidate) => candidate.name === name);
  if (found === undefined) throw new Error(`unknown token ${name}`);
  return found[mode];
};

describe('mist', () => {
  it('has the four clouds of the app, with rounds of 40 to 56 seconds and closed paths', () => {
    expect(mist.clouds.map((cloud) => cloud.round)).toEqual([40, 48, 56, 52]);
    for (const { stops } of mist.clouds) {
      expect(stops[0]?.time).toBe(0);
      expect(stops.at(-1)).toEqual({ ...stops[0], time: 1 });
    }
  });

  it('rests after the app\'s limit: 60 seconds', () => {
    expect(mist.limit).toBe(60);
    // Each path runs a share of its rounds and keeps its last place.
    expect(css).toMatch(/\.mist > i \{ animation: mist-1 var\(--mist-round-1\)[^}]*var\(--mist-rounds-1\) both; \}/);
  });

  it('moves only where motion is welcome, and only by transform', () => {
    const still = css.slice(0, css.indexOf('/* Motion: one layer'));
    expect(still).not.toMatch(/animation[^;]*mist/);
    expect(css).toMatch(/\.mist \{[^}]*position: fixed[^}]*pointer-events: none/);
  });

  it('is drawn as a soft gradient, mirrored in right-to-left', () => {
    expect(cloudGradient('#FFD2BD', [1, 0])).toBe('radial-gradient(closest-side, #FFD2BDFF 0%, #FFD2BD00 100%)');
    expect(cloudPlace({ time: 0, across: -0.18, down: 0.5 })).toBe('translate(calc(-18vw * var(--mist-dir)), calc(50 * var(--mist-line)))');
  });

  it('leaves the plain page where no cloud is', () => {
    expect(mixed(mist, 'light', token('bg', 'light'), [0, 0, 0, 0])).toBe(token('bg', 'light'));
  });

  it.each(['light', 'dark', 'lightIncreased', 'darkIncreased'] as const)('%s: titles, lines and links read on every mix of the clouds', (mode) => {
    const mixes = everyMix(mist, mode, token('bg', mode));
    const minimum = mode.endsWith('Increased') ? 7 : 4.5;
    for (const name of ['ink', 'ink2', 'roseDeepText']) {
      expect(Math.min(...mixes.map((behind) => contrastRatio(token(name, mode), behind))), name).toBeGreaterThanOrEqual(minimum);
    }
  });

  it('links and the focus ring turn to the deeper accent on it, and back on a surface', () => {
    expect(css).toMatch(/\.on-mist \{[^}]*--link: var\(--rose-deep-text\); --focus: var\(--rose-deep-text\)/);
    expect(css).toMatch(/\.on-mist \.card, \.on-mist \.well, \.on-mist \.bar, \.on-mist dialog \{ --link: var\(--rose-text\); --focus: var\(--rose-text\); \}/);
  });
});
