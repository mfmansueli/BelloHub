// Keeps the words of a heading whole (lib/fitWords.ts): measures its longest word in its own font and sets
// --fit-scale on the element, again when the column changes width or the web font arrives.

import type { RefObject } from 'preact';
import { useLayoutEffect } from 'preact/hooks';

import { fitScale, wordsOf } from '../lib/fitWords';

let canvas: HTMLCanvasElement | null = null;

function widestWord(element: HTMLElement): number {
  canvas ??= document.createElement('canvas');
  let context: CanvasRenderingContext2D | null = null;
  try {
    context = canvas.getContext('2d');
  } catch {
    // A browser (or test DOM) without canvas measuring keeps the title at its size; overflow-wrap still holds it in.
    return 0;
  }
  if (context === null) return 0;
  // Measured at the unscaled size, so the scale never feeds back into its own measurement.
  element.style.removeProperty('--fit-scale');
  context.font = getComputedStyle(element).font;
  return Math.max(0, ...wordsOf(element.textContent).map((word) => context.measureText(word).width));
}

export function useFitTitle(ref: RefObject<HTMLElement>, text: string): void {
  useLayoutEffect(() => {
    const element = ref.current;
    if (element === null) return;
    const fit = (): void => {
      // No layout yet (or a test DOM): nothing to fit against.
      if (element.clientWidth === 0) return;
      const widest = widestWord(element);
      const scale = fitScale(widest, element.clientWidth);
      if (scale < 1) element.style.setProperty('--fit-scale', String(scale));
    };
    fit();
    const observer = typeof ResizeObserver === 'undefined' ? null : new ResizeObserver(fit);
    observer?.observe(element.parentElement ?? element);
    // The web font changes the widths: measure again once it arrives (absent in a test DOM).
    if ('fonts' in document) void document.fonts.ready.then(fit);
    return () => {
      observer?.disconnect();
    };
  }, [ref, text]);
}
