// F3: the finger signature as numbers (D191). The pad records strokes in its own units (0 to 1 across and down) so a
// signature drawn on a small phone and one drawn on a large one come out the same; these functions turn them into the
// path the page draws and the picture that is sealed. Pure: the canvas work is the component's.

import type { Stroke } from './types';

/** The pad is three times wider than tall, like the line on a paper form. */
export const PAD_ASPECT = 3;
/** The sealed picture: 900 by 300 px, black ink on a transparent ground. */
export const SIGNATURE_PNG = { width: 900, height: 300 } as const;
/** Points closer than this (in pad units) add nothing but size. */
const MIN_STEP = 0.004;
/** A signature with more points than this is cut: a scribble that long is not a signature, and it must stay small. */
export const MAX_POINTS = 4000;

/** A point where the finger is, in pad units, from its place in the pad's box (CSS pixels), clamped inside. */
export function padPoint(clientX: number, clientY: number, box: { readonly left: number; readonly top: number; readonly width: number; readonly height: number }): { x: number; y: number } {
  const clamp = (value: number): number => Math.min(1, Math.max(0, value));
  return { x: clamp((clientX - box.left) / Math.max(1, box.width)), y: clamp((clientY - box.top) / Math.max(1, box.height)) };
}

/** The strokes with one more point on the last one (a new stroke when `start`), skipping points that barely moved. */
export function addPoint(strokes: readonly Stroke[], point: { x: number; y: number }, start: boolean): Stroke[] {
  const total = strokes.reduce((sum, stroke) => sum + stroke.points.length, 0);
  if (total >= MAX_POINTS) return [...strokes];
  if (start) return [...strokes, { points: [point] }];
  const last = strokes[strokes.length - 1];
  if (last === undefined) return [{ points: [point] }];
  const previous = last.points[last.points.length - 1];
  if (previous !== undefined && Math.hypot(point.x - previous.x, point.y - previous.y) < MIN_STEP) return [...strokes];
  return [...strokes.slice(0, -1), { points: [...last.points, point] }];
}

/** The strokes as one SVG path in a `width` by `height` box (a lone tap is a dot). */
export function strokesPath(strokes: readonly Stroke[], width: number, height: number): string {
  const round = (value: number): string => String(Math.round(value * 10) / 10);
  return strokes
    .map((stroke) => {
      const [first, ...rest] = stroke.points;
      if (first === undefined) return '';
      const start = `M${round(first.x * width)} ${round(first.y * height)}`;
      if (rest.length === 0) return `${start}h0.1`;
      return start + rest.map((point) => `L${round(point.x * width)} ${round(point.y * height)}`).join('');
    })
    .join('');
}

/** The strokes rounded to three decimals: what travels, small and still exact enough to redraw. */
export function compactStrokes(strokes: readonly Stroke[]): Stroke[] {
  const round = (value: number): number => Math.round(value * 1000) / 1000;
  return strokes.map((stroke) => ({ points: stroke.points.map((point) => ({ x: round(point.x), y: round(point.y) })) }));
}
