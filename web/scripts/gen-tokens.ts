// Generates src/styles/tokens.generated.css from the iOS design tokens, so the app and the web share one source
// (docs/10-WEB-BOOKING.md section 7: "generated into CSS variables by a script that reads the DS token file").
//
// It reads BelloHub/DesignSystem/Tokens/{Palette,HeroPalette,AvatarPalette,MistPalette,PersonRowMetrics,Spacing,Radius,
// Elevation,Typography,Motion}.swift and Motion/MistDrift.swift, so a change to a color in Swift changes the page on the next build, and the contrast check
// (scripts/check-contrast.ts) reads the same files. The output is git-ignored and rebuilt by `npm run gen`.

import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { cloudGradient, cloudPlace, readMist } from './lib/mist';
import { kebab, parseAliases, parseAvatar, parseColors, parseNumbers, readToken, type ColorToken } from './lib/swift-tokens';

const target = resolve(dirname(fileURLToPath(import.meta.url)), '../src/styles/tokens.generated.css');

const rem = (px: number): string => `${Number((px / 16).toFixed(4))}rem`;
const line = (name: string, value: string): string => `  --${name}: ${value};`;

interface Appearance {
  readonly light: string[];
  readonly dark: string[];
  readonly lightMore: string[];
  readonly darkMore: string[];
}

function addColor(into: Appearance, name: string, color: ColorToken): void {
  into.light.push(line(name, color.light));
  if (color.dark !== color.light) into.dark.push(line(name, color.dark));
  if (color.lightIncreased !== color.light) into.lightMore.push(line(name, color.lightIncreased));
  if (color.darkIncreased !== color.dark) into.darkMore.push(line(name, color.darkIncreased));
}

function colors(): Appearance {
  const appearance: Appearance = { light: [], dark: [], lightMore: [], darkMore: [] };
  const palette = readToken('Palette.swift');
  const tokens = parseColors(palette);
  for (const color of tokens) addColor(appearance, kebab(color.name), color);
  for (const [alias, original] of parseAliases(palette)) {
    if (tokens.some((c) => c.name === original)) appearance.light.push(line(kebab(alias), `var(--${kebab(original)})`));
  }
  const avatar = parseAvatar(readToken('AvatarPalette.swift'));
  for (const part of ['start', 'end', 'text'] as const) {
    for (const [kind, color] of Object.entries(avatar[part])) addColor(appearance, `avatar-${kebab(kind)}-${part}`, color);
  }
  // The light rim at the top of the circle and the soft shade at its bottom (D159): white or black at some opacity.
  const source = readToken('AvatarPalette.swift');
  const rim = /static let rim = [\s\S]*?\.dark \? ([\d.]+) : ([\d.]+)/.exec(source);
  const shade = /static let shade = [\s\S]*?UIColor\(white: (\d), alpha: ([\d.]+)\) : UIColor\(white: (\d), alpha: ([\d.]+)\)/.exec(source);
  if (rim === null || shade === null) throw new Error('avatar: no rim or shade');
  const gray = (white: string | undefined, alpha: string | undefined): string => (Number(white) === 1 ? `rgba(255,255,255,${alpha ?? ''})` : `rgba(0,0,0,${alpha ?? ''})`);
  appearance.light.push(line('avatar-rim', gray('1', rim[2])), line('avatar-shade', gray(shade[3], shade[4])));
  appearance.dark.push(line('avatar-rim', gray('1', rim[1])), line('avatar-shade', gray(shade[1], shade[2])));
  mist.clouds.forEach((cloud, index) => {
    const name = `mist-cloud-${String(index + 1)}`;
    appearance.light.push(line(name, cloudGradient(cloud.color.light, mist.edge)));
    appearance.dark.push(line(name, cloudGradient(cloud.color.dark, mist.edge)));
    const opacity = `mist-opacity-${String(index + 1)}`;
    appearance.light.push(line(opacity, String(mist.opacities.light[index])));
    appearance.dark.push(line(opacity, String(mist.opacities.dark[index])));
    appearance.lightMore.push(line(opacity, String(mist.opacities.lightIncreased[index])));
    appearance.darkMore.push(line(opacity, String(mist.opacities.darkIncreased[index])));
  });
  return appearance;
}

/**
 * The mist's size, speed and first places. It moves for `Motion.ambientLimit` seconds and rests where it is: that many
 * seconds as a share of each cloud's round is how many times its path runs, so the page needs no script for it.
 */
function mistTokens(): string[] {
  return [
    line('mist-dir', '1'),
    line('mist-line', '1vh'),
    line('mist-diameter', `min(${String(mist.diameterShare * 100)}vw, ${String(mist.maxDiameter)}px)`),
    line('mist-reach', String(mist.reach)),
    ...mist.clouds.flatMap((cloud, index) => [
      line(`mist-round-${String(index + 1)}`, `${String(Number(cloud.round.toFixed(2)))}s`),
      line(`mist-rounds-${String(index + 1)}`, String(Number((mist.limit / cloud.round).toFixed(4)))),
      ...cloud.stops.slice(0, 1).map((stop) => line(`mist-place-${String(index + 1)}`, cloudPlace(stop))),
    ]),
  ];
}

function mistPaths(): string {
  return mist.clouds
    .map((cloud, index) => {
      const stops = cloud.stops.map((stop) => `  ${String(Number((stop.time * 100).toFixed(2)))}% { transform: ${cloudPlace(stop)}; }`);
      return `@keyframes mist-${String(index + 1)} {\n${stops.join('\n')}\n}`;
    })
    .join('\n');
}

function hero(): string[] {
  const source = readToken('HeroPalette.swift');
  const out = parseColors(source).map((c) => line(`hero-${kebab(c.name)}`, c.light));
  for (const match of source.matchAll(/static let (glowRoseOpacity|glowSageOpacity) = ([\d.]+)/g)) {
    out.push(line(`hero-${kebab(match[1] ?? '')}`, match[2] ?? ''));
  }
  return out;
}

/** Elevation layers: CSS blur is twice the SwiftUI radius and the spread is minus the radius (docs/08 section 4). */
function shadows(): string[] {
  const source = readToken('Elevation.swift');
  const tint = source.match(/static let tint = Color\(hex: (0x[0-9A-Fa-f]+)\)/)?.[1] ?? '0x462D1E';
  const rgb = (tint.replace(/^0x/i, '').match(/../g) ?? []).map((p) => parseInt(p, 16)).join(',');
  const out: string[] = [];
  const layer = String.raw`Layer\(opacity: ([\d.]+), radius: ([\d.]+), offsetY: (-?[\d.]+)\)`;
  for (const row of source.matchAll(new RegExp(String.raw`case \.(e1|e2|sheet): \(${layer}, ${layer}\)`, 'g'))) {
    const [, name = '', cOpacity = '0', cRadius = '0', cY = '0', aOpacity = '0', aRadius = '0', aY = '0'] = row;
    const contact = Number(cOpacity) === 0 ? '' : `0 ${cY}px ${Number(cRadius) * 2}px rgba(${rgb},${cOpacity}), `;
    const spread = name === 'sheet' ? -12 : -Number(aRadius);
    out.push(line(name, `${contact}0 ${aY}px ${Number(aRadius) * 2}px ${spread}px rgba(${rgb},${aOpacity})`));
  }
  return out;
}

function typography(): string[] {
  const source = readToken('Typography.swift');
  const out: string[] = [];
  for (const row of source.matchAll(/static let (\w+) = (?:serif|sans)\((\d+),/g)) {
    out.push(line(`fs-${kebab(row[1] ?? '')}`, rem(Number(row[2]))));
  }
  out.push(line('display-tracking', `${source.match(/displayTracking: CGFloat = (-?[\d.]+)/)?.[1] ?? '-0.015'}em`));
  out.push(line('tall-script-line-height', source.match(/tallScriptMultiplier: CGFloat = ([\d.]+)/)?.[1] ?? '1.15'));
  return out;
}

function motion(): string[] {
  const source = readToken('Motion.swift');
  const out: string[] = [];
  for (const m of source.matchAll(/static let (press|fade|rise|sheet|pop|ring|draw|sheen|glow|pulse|bar) = ([\d.]+)/g)) {
    out.push(line(`dur-${m[1]}`, `${m[2]}s`));
  }
  for (const name of ['ease', 'soft'] as const) {
    const found = source.match(new RegExp(`static func ${name}[\\s\\S]*?timingCurve\\(([\\d.]+), ([\\d.]+), ([\\d.]+), ([\\d.]+)`));
    if (found !== null) out.push(line(name, `cubic-bezier(${[1, 2, 3, 4].map((i) => Number(found[i])).join(',')})`));
  }
  const pick = (pattern: RegExp, fallback: string): string => source.match(pattern)?.[1] ?? fallback;
  out.push(line('rise-offset', `${pick(/riseOffset: CGFloat = (\d+)/, '14')}px`));
  out.push(line('stagger', `${pick(/static let stagger = ([\d.]+)/, '0.04')}s`));
  out.push(line('late-delay', `${pick(/static let lateDelay = ([\d.]+)/, '0.36')}s`));
  out.push(line('bar-delay', `${pick(/static let barDelay = ([\d.]+)/, '0.18')}s`));
  out.push(line('press-scale', pick(/pressScale: CGFloat = ([\d.]+)/, '0.97')));
  out.push(line('press-scale-row', pick(/pressScaleRow: CGFloat = ([\d.]+)/, '0.985')));
  return out;
}

function rule(selector: string, lines: readonly string[]): string {
  return lines.length === 0 ? '' : `${selector} {\n${lines.join('\n')}\n}\n`;
}

function indent(text: string): string {
  return text
    .split('\n')
    .map((row) => (row === '' ? row : `  ${row}`))
    .join('\n');
}

const mist = readMist();
const appearance = colors();
const person = parseNumbers(readToken('PersonRowMetrics.swift')).map(([name, value]) => line(`person-${kebab(name)}`, `${value}px`));
const spacing = parseNumbers(readToken('Spacing.swift')).map(([name, value]) => line(`space-${kebab(name)}`, `${value}px`));
const radius = parseNumbers(readToken('Radius.swift')).map(([name, value]) => line(`radius-${kebab(name)}`, `${value}px`));

const output = `/* Generated by scripts/gen-tokens.ts from BelloHub/DesignSystem/Tokens/*.swift. Do not edit. */

${rule(':root', [...appearance.light, ...hero(), ...spacing, ...radius, ...person, ...shadows(), ...typography(), ...motion(), ...mistTokens(), '  color-scheme: light;'])}
/* Order matters: the dark rules come after the light increased-contrast ones and override them in dark mode. */
@media (prefers-contrast: more) {
${indent(rule(':root', appearance.lightMore))}}
@media (prefers-color-scheme: dark) {
${indent(rule(':root', [...appearance.dark, '  color-scheme: dark;']))}}
@media (prefers-color-scheme: dark) and (prefers-contrast: more) {
${indent(rule(':root', appearance.darkMore))}}
/* The largest the window gets, so a toolbar that comes and goes on a phone does not move the mist. */
@supports (height: 1lvh) {
  :root { --mist-line: 1lvh; }
}
[dir='rtl']:root { --mist-dir: -1; }
${mistPaths()}
`;

mkdirSync(dirname(target), { recursive: true });
writeFileSync(target, output);
