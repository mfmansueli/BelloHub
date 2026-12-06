// F3: the signature as the picture that is sealed with the consent (D191): black ink on a transparent ground, as a PNG
// of at most 64 KiB (F1's `ConsentSignature.maxDrawingBytes`). A canvas writes no metadata. Black, whatever the page's
// theme: the copy is a document. When she signs with her typed name (the accessible way, WCAG 2.5.1), the picture is
// her name written in the page's script face, so every signed consent carries a picture of its signature.

import { SIGNATURE_PNG, strokesPath } from './signature';
import type { Stroke } from './types';

/** F1: the drawing a consent carries, decoded. */
export const MAX_SIGNATURE_BYTES = 64 * 1024;

function png(width: number, height: number, draw: (context: CanvasRenderingContext2D) => void): string | null {
  const canvas = document.createElement('canvas');
  canvas.width = width;
  canvas.height = height;
  const context = canvas.getContext('2d');
  if (context === null) return null;
  context.strokeStyle = '#000000';
  context.fillStyle = '#000000';
  draw(context);
  const url = canvas.toDataURL('image/png');
  if (!url.startsWith('data:image/png;base64,')) return null;
  const base64 = url.slice(url.indexOf(',') + 1);
  // base64 is four characters for three bytes.
  return (base64.length * 3) / 4 <= MAX_SIGNATURE_BYTES ? base64 : null;
}

/** The drawn strokes as a PNG (base64, no `data:` prefix): 900 by 300, or 600 by 200 when that is too big. */
export function signaturePng(strokes: readonly Stroke[]): string | null {
  if (typeof Path2D === 'undefined') return null;
  for (const scale of [1, 2 / 3]) {
    const width = Math.round(SIGNATURE_PNG.width * scale);
    const height = Math.round(SIGNATURE_PNG.height * scale);
    const made = png(width, height, (context) => {
      context.lineWidth = 7 * scale;
      context.lineCap = 'round';
      context.lineJoin = 'round';
      context.stroke(new Path2D(strokesPath(strokes, width, height)));
    });
    if (made !== null) return made;
  }
  return null;
}

/** Her typed name as the signature's picture, centred, shrunk to fit the width. */
export function typedSignaturePng(name: string): string | null {
  const text = name.trim();
  if (text === '') return null;
  const { width, height } = SIGNATURE_PNG;
  return png(width, height, (context) => {
    let size = 96;
    const font = (px: number): string => `italic ${String(px)}px Fraunces, Georgia, serif`;
    context.font = font(size);
    while (size > 24 && context.measureText(text).width > width * 0.9) {
      size -= 6;
      context.font = font(size);
    }
    context.textAlign = 'center';
    context.textBaseline = 'middle';
    context.fillText(text, width / 2, height / 2);
  });
}
