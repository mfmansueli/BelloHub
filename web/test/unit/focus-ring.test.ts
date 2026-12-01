// WCAG 2.4.13 Focus Appearance (AAA, accessibility-excellence.md §2.6): the focus ring is at least 2 CSS px thick and
// 3:1 against every surface it is drawn on (it sits 2 px outside the control, so what is behind it is the control's
// container), in light, dark and both with Increase Contrast. Measured from the iOS palette, the one source of the web
// tokens. The ring on the graphite hero uses the hero ink, because rose-text is under 3:1 there.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { describe, expect, it } from 'vitest';

import { contrastRatio, parseColors, readToken, type ColorToken } from '../../scripts/lib/swift-tokens';

const MODES = ['light', 'dark', 'lightIncreased', 'darkIncreased'] as const;
const css = (name: string): string => readFileSync(fileURLToPath(new URL(`../../src/styles/${name}`, import.meta.url)), 'utf8');
const palette = parseColors(readToken('Palette.swift'));
const hero = parseColors(readToken('HeroPalette.swift'));
const token = (list: readonly ColorToken[], name: string): ColorToken => {
  const found = list.find((candidate) => candidate.name === name);
  if (found === undefined) throw new Error(`unknown token ${name}`);
  return found;
};

// The containers a focusable control sits in: the page, cards and sheets, wells and inputs, and the two notice cards
// (D125: a level 1 status line has no box, so it sits on the page or the card). The sage wash stays measured for chips.
const SURFACES = ['bg', 'surface', 'sunken', 'amberBg', 'coralBg', 'sageWash'] as const;

describe('focus ring', () => {
  it('is a 3 px outline in the focus colour, and the focus colour is rose-text', () => {
    const base = css('base.css');
    expect(base).toMatch(/--focus:\s*var\(--rose-text\)/);
    const width = Number(/:focus-visible\s*\{\s*outline:\s*(\d+)px solid var\(--focus\)/.exec(base)?.[1] ?? 0);
    expect(width).toBeGreaterThanOrEqual(2);
  });

  it('a field shows focus on its own border (rose-text, 2 px), with no second ring around it', () => {
    const components = css('components.css');
    const rule = /\.input:focus, \.textarea:focus, \.select:focus \{([^}]*)\}/.exec(components)?.[1] ?? '';
    expect(rule).toMatch(/outline:\s*none/);
    expect(rule).toMatch(/border-color:\s*var\(--focus\)/);
    expect(rule).toMatch(/box-shadow:\s*inset 0 0 0 0\.5px var\(--focus\)/);
    // 1.5 px border + 0.5 px inset = 2 px; forced colours get the system outline instead.
    expect(components).toMatch(/\.input, \.textarea, \.select \{[^}]*border:\s*1\.5px solid/);
    expect(components).toMatch(/forced-colors[\s\S]*\.input:focus, \.textarea:focus, \.select:focus \{\s*outline:\s*2px solid Highlight/);
  });

  it('turns to the hero ink on the graphite hero', () => {
    expect(css('components.css')).toMatch(/\.hero\s*\{\s*--focus:\s*var\(--hero-ink\)/);
  });

  for (const mode of MODES) {
    it.each(SURFACES)(`${mode}: rose-text is at least 3:1 on %s`, (surface) => {
      expect(contrastRatio(token(palette, 'roseText')[mode], token(palette, surface)[mode])).toBeGreaterThanOrEqual(3);
    });

    it.each(['gradientStart', 'gradientEnd'])(`${mode}: the hero ink is at least 3:1 on the hero %s`, (end) => {
      expect(contrastRatio(token(hero, 'ink')[mode], token(hero, end)[mode])).toBeGreaterThanOrEqual(3);
    });
  }
});
