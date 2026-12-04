// Photos the client chooses, re-encoded in a canvas, which strips EXIF (location, device) because a canvas never copies
// metadata: for the skin check-in (docs/10 section 5) a JPEG of at most 1.5 MB, and for her photo of herself after
// booking (D177) the centre square at 400 by 400 px, at most 120 KB. The result is a data URL (the page's CSP allows
// `data:` images, not `blob:`), and it only ever lives in memory.

/** Base64 of the JPEG must stay within 1.5 MB (docs/06 section 3.4); the raw bytes are a third smaller. */
export const MAX_PHOTO_BASE64 = 1_500_000;
const LONGEST_SIDE = 1600;

export function scaledSize(width: number, height: number, longest: number): { width: number; height: number } {
  const scale = Math.min(1, longest / Math.max(width, height));
  return { width: Math.max(1, Math.round(width * scale)), height: Math.max(1, Math.round(height * scale)) };
}

async function decode(file: File): Promise<{ source: CanvasImageSource; width: number; height: number; close: () => void }> {
  if (typeof createImageBitmap === 'function') {
    // `from-image` applies the EXIF orientation before the metadata is dropped, so the photo is not rotated.
    const bitmap = await createImageBitmap(file, { imageOrientation: 'from-image' });
    return { source: bitmap, width: bitmap.width, height: bitmap.height, close: () => { bitmap.close(); } };
  }
  const url = URL.createObjectURL(file);
  try {
    const image = new Image();
    image.decoding = 'async';
    image.src = url;
    await image.decode();
    return { source: image, width: image.naturalWidth, height: image.naturalHeight, close: () => undefined };
  } finally {
    URL.revokeObjectURL(url);
  }
}

export interface EncodedPhoto {
  /** `data:image/jpeg;base64,...` for the preview. */
  readonly dataUrl: string;
  /** The base64 alone, for the sealed payload. */
  readonly base64: string;
}

/** Why a photo of herself could not be used: the browser cannot read it, or it cannot be made small enough. */
export class PhotoError extends Error {
  constructor(readonly reason: 'unreadable' | 'tooBig') {
    super(reason);
    this.name = 'PhotoError';
  }
}

/** D177: the side of her photo of herself, in px, and the largest JPEG it may be (its base64 is a third longer). */
export const AVATAR_SIDE = 400;
export const MAX_AVATAR_BYTES = 120_000;
export const MAX_AVATAR_BASE64 = Math.ceil(MAX_AVATAR_BYTES / 3) * 4;
/** A file bigger than this is refused before it is read: no phone photo is that big, and decoding it could stall. */
export const MAX_AVATAR_SOURCE_BYTES = 40 * 1024 * 1024;

/** The largest square in the middle of a width by height picture: where it starts and how big it is. */
export function centreSquare(width: number, height: number): { x: number; y: number; side: number } {
  const side = Math.max(1, Math.min(width, height));
  return { x: Math.max(0, Math.floor((width - side) / 2)), y: Math.max(0, Math.floor((height - side) / 2)), side };
}

/**
 * D177: her photo of herself, as the professional will see it in a circle: the centre square of the picture, drawn at
 * 400 by 400 px and re-encoded as a JPEG of at most 120 KB (no EXIF, no location). Throws a PhotoError.
 */
export async function squarePhoto(file: File): Promise<EncodedPhoto> {
  if (file.size > MAX_AVATAR_SOURCE_BYTES) throw new PhotoError('tooBig');
  let decoded: Awaited<ReturnType<typeof decode>>;
  try {
    decoded = await decode(file);
  } catch {
    throw new PhotoError('unreadable');
  }
  try {
    const square = centreSquare(decoded.width, decoded.height);
    const canvas = document.createElement('canvas');
    canvas.width = AVATAR_SIDE;
    canvas.height = AVATAR_SIDE;
    const context = canvas.getContext('2d');
    if (context === null) throw new PhotoError('unreadable');
    // A transparent picture (a PNG) gets a white ground, as a JPEG has no transparency.
    context.fillStyle = '#ffffff';
    context.fillRect(0, 0, AVATAR_SIDE, AVATAR_SIDE);
    context.drawImage(decoded.source, square.x, square.y, square.side, square.side, 0, 0, AVATAR_SIDE, AVATAR_SIDE);
    for (const quality of [0.85, 0.75, 0.65, 0.5, 0.4]) {
      const dataUrl = canvas.toDataURL('image/jpeg', quality);
      if (!dataUrl.startsWith('data:image/jpeg;base64,')) throw new PhotoError('unreadable');
      const base64 = dataUrl.slice(dataUrl.indexOf(',') + 1);
      if (base64.length <= MAX_AVATAR_BASE64) return { dataUrl, base64 };
    }
    throw new PhotoError('tooBig');
  } finally {
    decoded.close();
  }
}

/** Throws when the file is not an image the browser can decode or cannot be made small enough. */
export async function reencodePhoto(file: File): Promise<EncodedPhoto> {
  const decoded = await decode(file);
  try {
    let side = LONGEST_SIDE;
    for (let attempt = 0; attempt < 6; attempt += 1) {
      const size = scaledSize(decoded.width, decoded.height, side);
      const canvas = document.createElement('canvas');
      canvas.width = size.width;
      canvas.height = size.height;
      const context = canvas.getContext('2d');
      if (context === null) throw new Error('no canvas');
      context.fillStyle = '#ffffff';
      context.fillRect(0, 0, size.width, size.height);
      context.drawImage(decoded.source, 0, 0, size.width, size.height);
      for (const quality of [0.82, 0.7, 0.55]) {
        const dataUrl = canvas.toDataURL('image/jpeg', quality);
        const base64 = dataUrl.slice(dataUrl.indexOf(',') + 1);
        if (base64.length <= MAX_PHOTO_BASE64) return { dataUrl, base64 };
      }
      side = Math.round(side * 0.75);
    }
    throw new Error('too large');
  } finally {
    decoded.close();
  }
}
