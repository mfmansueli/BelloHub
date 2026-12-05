// F3: the drawn signature as the picture that is sealed with the consent (D191): 900 by 300 px, black ink on a
// transparent ground, as a PNG. A canvas writes no metadata. Black, whatever the page's theme: the copy is a document.

import { SIGNATURE_PNG, strokesPath } from './signature';
import type { Stroke } from './types';

/** The PNG as base64 (no `data:` prefix), or null when the browser has no 2D canvas or Path2D. */
export function signaturePng(strokes: readonly Stroke[]): string | null {
  if (typeof Path2D === 'undefined') return null;
  const canvas = document.createElement('canvas');
  canvas.width = SIGNATURE_PNG.width;
  canvas.height = SIGNATURE_PNG.height;
  const context = canvas.getContext('2d');
  if (context === null) return null;
  context.strokeStyle = '#000000';
  context.lineWidth = 7;
  context.lineCap = 'round';
  context.lineJoin = 'round';
  context.stroke(new Path2D(strokesPath(strokes, SIGNATURE_PNG.width, SIGNATURE_PNG.height)));
  const url = canvas.toDataURL('image/png');
  return url.startsWith('data:image/png;base64,') ? url.slice(url.indexOf(',') + 1) : null;
}
