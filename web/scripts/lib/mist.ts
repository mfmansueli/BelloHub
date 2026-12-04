// The drifting mist (D164) read from the app (MistPalette.swift, MistDrift.swift, Motion.swift): the colors, how much
// is seen, the soft edge, the paths, the speed and the rest after 60 seconds. One source for the CSS (gen-tokens.ts) and
// for the contrast check (check-contrast.ts).

import { hex, parseColors, readToken, type ColorToken } from './swift-tokens';

export type Mode = 'light' | 'dark' | 'lightIncreased' | 'darkIncreased';

interface Stop {
  readonly time: number;
  /** The top leading corner of the cloud's square, as shares of the window's width and height. */
  readonly across: number;
  readonly down: number;
}

export interface MistCloud {
  readonly color: ColorToken;
  /** Seconds of one round. */
  readonly round: number;
  readonly stops: readonly Stop[];
}

export interface Mist {
  readonly clouds: readonly MistCloud[];
  readonly opacities: Readonly<Record<Mode, readonly number[]>>;
  readonly edge: readonly number[];
  readonly reach: number;
  readonly diameterShare: number;
  readonly maxDiameter: number;
  /** Seconds it moves before it rests where it is. */
  readonly limit: number;
}

/** With no client the page wears the brand's four colors, in the order the app draws them (`MistPalette.colors`). */
const COLORS = ['orange', 'violet', 'plum', 'teal'] as const;

function found(source: string, pattern: RegExp): string {
  const value = pattern.exec(source)?.[1];
  if (value === undefined) throw new Error(`mist: nothing matches ${String(pattern)}`);
  return value;
}

const numbers = (list: string): number[] => list.split(',').map(Number);

export function readMist(): Mist {
  const palette = readToken('MistPalette.swift');
  const drift = readToken('../Motion/MistDrift.swift');
  const motion = readToken('Motion.swift');
  const colors = parseColors(palette);
  const fastest = Number(found(motion, /static let mistRound: TimeInterval = ([\d.]+)/));
  const paths = [...drift.matchAll(/Cloud\(round: ([\d.]+), stops: \[([\s\S]*?)\n\s*\]\)/g)].map((match) => ({
    round: Number(match[1]) * fastest,
    stops: [...(match[2] ?? '').matchAll(/Stop\((-?[\d.]+), (-?[\d.]+), (-?[\d.]+)\)/g)].map((stop) => ({
      time: Number(stop[1]),
      across: Number(stop[2]),
      down: Number(stop[3]),
    })),
  }));
  if (paths.length !== COLORS.length) throw new Error(`mist: ${String(paths.length)} clouds, expected ${String(COLORS.length)}`);
  const clouds = COLORS.map((name, index) => {
    const color = colors.find((candidate) => candidate.name === name);
    const path = paths[index];
    if (color === undefined || path === undefined || path.stops.length < 2) throw new Error(`mist: no cloud ${name}`);
    return { color, ...path };
  });
  const drawn = /isDark \? \[([^\]]+)\] : \[([^\]]+)\]/.exec(palette);
  if (drawn === null) throw new Error('mist: no opacities');
  const presence = Number(found(palette, /static let presence = ([\d.]+)/));
  const increased = Number(found(palette, /static let increasedPresence = ([\d.]+)/));
  const dark = numbers(drawn[1] ?? '');
  const light = numbers(drawn[2] ?? '');
  const scaled = (list: readonly number[], by: number): number[] => list.map((value) => Number((value * by).toFixed(3)));
  return {
    clouds,
    opacities: {
      light: scaled(light, presence),
      dark: scaled(dark, presence),
      lightIncreased: scaled(light, increased),
      darkIncreased: scaled(dark, increased),
    },
    edge: numbers(found(palette, /static let edge = \[([^\]]+)\]/)),
    reach: Number(found(palette, /static let reach: CGFloat = ([\d.]+)/)),
    diameterShare: Number(found(drift, /diameterShare: CGFloat = ([\d.]+)/)),
    maxDiameter: Number(found(drift, /maxDiameter: CGFloat = ([\d.]+)/)),
    limit: Number(found(motion, /static let ambientLimit: TimeInterval = ([\d.]+)/)),
  };
}

/** The cloud as the app draws it: one radial gradient with the soft edge, no blur to run in every frame. */
export function cloudGradient(color: string, edge: readonly number[]): string {
  const stops = edge.map((alpha, index) => {
    const channel = Math.round(alpha * 255).toString(16).padStart(2, '0').toUpperCase();
    return `${color}${channel} ${String((index / (edge.length - 1)) * 100)}%`;
  });
  return `radial-gradient(closest-side, ${stops.join(', ')})`;
}

/** Where the cloud's box is moved to; `--mist-dir` mirrors it in right-to-left. */
export function cloudPlace(stop: Stop): string {
  const share = (value: number): string => String(Number((value * 100).toFixed(2)));
  return `translate(calc(${share(stop.across)}vw * var(--mist-dir)), calc(${share(stop.down)} * var(--mist-line)))`;
}

type RGB = readonly [number, number, number];

const rgb = (color: string): RGB => {
  const value = parseInt(hex(color.replace('#', '0x')).slice(1), 16);
  return [(value >> 16) & 255, (value >> 8) & 255, value & 255];
};

const toHex = (color: readonly number[]): string => `#${color.map((part) => Math.round(part).toString(16).padStart(2, '0')).join('').toUpperCase()}`;

/** The page under the clouds, each covering its share (0 to 1), in the order they are drawn. */
export function mixed(mist: Mist, mode: Mode, ground: string, cover: readonly number[]): string {
  let color: RGB = rgb(ground);
  mist.clouds.forEach((cloud, index) => {
    const alpha = (cover[index] ?? 0) * (mist.opacities[mode][index] ?? 0);
    const over = rgb(cloud.color[mode]);
    color = [0, 1, 2].map((part) => (over[part] ?? 0) * alpha + (color[part] ?? 0) * (1 - alpha)) as unknown as RGB;
  });
  return toHex(color);
}

const STEPS = [0, 0.25, 0.5, 0.75, 1] as const;

/**
 * Every color the mist can make: any of the clouds over any other, each from nothing to its strongest point. No window
 * size and no moment of the paths can be outside it, so text that reads on all of these reads everywhere.
 */
export function everyMix(mist: Mist, mode: Mode, ground: string): string[] {
  const strongest = mist.edge[0] ?? 1;
  const covers = mist.clouds.reduce<number[][]>((list) => list.flatMap((cover) => STEPS.map((step) => [...cover, step * strongest])), [[]]);
  return [...new Set(covers.map((cover) => mixed(mist, mode, ground, cover)))];
}
