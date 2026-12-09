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
 * The JPEG without its application segments (APP1 to APP15: EXIF, XMP, colour profiles, Photoshop data) and comments.
 * A canvas never copies the camera's metadata, but a browser's own encoder may add some of its own (Safari writes an
 * EXIF block): the photo of herself goes with none at all. APP0 (the plain JFIF header) and the picture stay.
 */
export function stripJpegMetadata(bytes: Uint8Array): Uint8Array {
  if (bytes[0] !== 0xff || bytes[1] !== 0xd8) throw new PhotoError('unreadable');
  const kept: Uint8Array[] = [bytes.subarray(0, 2)];
  let at = 2;
  while (at + 1 < bytes.length) {
    if (bytes[at] !== 0xff) throw new PhotoError('unreadable');
    const marker = bytes[at + 1] ?? 0;
    // Fill bytes before a marker.
    if (marker === 0xff) {
      at += 1;
      continue;
    }
    // Start of scan: the rest is the picture itself.
    if (marker === 0xda) {
      kept.push(bytes.subarray(at));
      break;
    }
    if (at + 3 >= bytes.length) throw new PhotoError('unreadable');
    const end = at + 2 + (((bytes[at + 2] ?? 0) << 8) | (bytes[at + 3] ?? 0));
    const metadata = (marker >= 0xe1 && marker <= 0xef) || marker === 0xfe;
    if (!metadata) kept.push(bytes.subarray(at, end));
    at = end;
  }
  const out = new Uint8Array(kept.reduce((total, part) => total + part.length, 0));
  let offset = 0;
  for (const part of kept) {
    out.set(part, offset);
    offset += part.length;
  }
  return out;
}

function base64ToBytes(base64: string): Uint8Array {
  return Uint8Array.from(atob(base64), (char) => char.charCodeAt(0));
}

function bytesToBase64(bytes: Uint8Array): string {
  let binary = '';
  for (let at = 0; at < bytes.length; at += 0x8000) binary += String.fromCharCode(...bytes.subarray(at, at + 0x8000));
  return btoa(binary);
}

/**
 * D177: her photo of herself, as the professional will see it in a circle: the centre square of the picture, drawn at
 * 400 by 400 px and re-encoded as a JPEG of at most 120 KB, with no metadata at all (no EXIF, no location). Throws a
 * PhotoError. The consent's selfie taken with the phone's own camera app (D232) uses the same steps at its own size.
 */
export async function squarePhoto(file: File, side = AVATAR_SIDE, maxBytes = MAX_AVATAR_BYTES): Promise<EncodedPhoto> {
  const maxBase64 = Math.ceil(maxBytes / 3) * 4;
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
    canvas.width = side;
    canvas.height = side;
    const context = canvas.getContext('2d');
    if (context === null) throw new PhotoError('unreadable');
    // A transparent picture (a PNG) gets a white ground, as a JPEG has no transparency.
    context.fillStyle = '#ffffff';
    context.fillRect(0, 0, side, side);
    context.drawImage(decoded.source, square.x, square.y, square.side, square.side, 0, 0, side, side);
    for (const quality of [0.85, 0.75, 0.65, 0.5, 0.4]) {
      const encoded = canvas.toDataURL('image/jpeg', quality);
      if (!encoded.startsWith('data:image/jpeg;base64,')) throw new PhotoError('unreadable');
      const base64 = bytesToBase64(stripJpegMetadata(base64ToBytes(encoded.slice(encoded.indexOf(',') + 1))));
      if (base64.length <= maxBase64) return { dataUrl: `data:image/jpeg;base64,${base64}`, base64 };
    }
    throw new PhotoError('tooBig');
  } finally {
    decoded.close();
  }
}

/** F3 (forms plan C4): a photo the client sends with a form, at most 2048 px on its longest side, at most 3 MB. */
export const REQUEST_PHOTO_SIDE = 2048;
export const MAX_REQUEST_PHOTO_BYTES = 3 * 1024 * 1024;
/** A picture that big would not fit in a phone's memory once decoded: refused before it is opened. */
const MAX_REQUEST_SOURCE_BYTES = 40 * 1024 * 1024;

export interface ShrunkPhoto extends EncodedPhoto {
  readonly width: number;
  readonly height: number;
  /** The JPEG's size in bytes (not its base64). */
  readonly bytes: number;
}

/**
 * A canvas as a JPEG with no metadata at all: the canvas copies none of the camera's, and the encoder's own block (Safari
 * writes one) is cut out. Tries lower qualities until it is at most `maxBytes`; null when even the lowest is bigger.
 */
export function canvasJpeg(canvas: HTMLCanvasElement, maxBytes: number, qualities: readonly number[] = [0.85, 0.75, 0.65, 0.5]): { base64: string; bytes: number } | null {
  for (const quality of qualities) {
    const encoded = canvas.toDataURL('image/jpeg', quality);
    if (!encoded.startsWith('data:image/jpeg;base64,')) throw new PhotoError('unreadable');
    const bytes = stripJpegMetadata(base64ToBytes(encoded.slice(encoded.indexOf(',') + 1)));
    if (bytes.length <= maxBytes) return { base64: bytesToBase64(bytes), bytes: bytes.length };
  }
  return null;
}

/**
 * F3: a photo for her professional (a photo request, or a picture sent as a file): turned upright, made smaller (at
 * most 2048 px), re-encoded as a JPEG with no location or camera data, at most 3 MB. Throws a PhotoError.
 */
export async function shrinkPhoto(file: Blob, longest = REQUEST_PHOTO_SIDE): Promise<ShrunkPhoto> {
  if (file.size > MAX_REQUEST_SOURCE_BYTES) throw new PhotoError('tooBig');
  let decoded: Awaited<ReturnType<typeof decode>>;
  try {
    decoded = await decode(file as File);
  } catch {
    throw new PhotoError('unreadable');
  }
  try {
    let side = longest;
    for (let attempt = 0; attempt < 4; attempt += 1) {
      const size = scaledSize(decoded.width, decoded.height, side);
      const canvas = document.createElement('canvas');
      canvas.width = size.width;
      canvas.height = size.height;
      const context = canvas.getContext('2d');
      if (context === null) throw new PhotoError('unreadable');
      context.fillStyle = '#ffffff';
      context.fillRect(0, 0, size.width, size.height);
      context.drawImage(decoded.source, 0, 0, size.width, size.height);
      const jpeg = canvasJpeg(canvas, MAX_REQUEST_PHOTO_BYTES);
      if (jpeg !== null) return { dataUrl: `data:image/jpeg;base64,${jpeg.base64}`, base64: jpeg.base64, width: size.width, height: size.height, bytes: jpeg.bytes };
      side = Math.round(side * 0.75);
    }
    throw new PhotoError('tooBig');
  } finally {
    decoded.close();
  }
}

/** The bytes of a file as base64 (a PDF goes as it is: there is no picture in it to re-encode). */
export async function fileBase64(file: Blob): Promise<string> {
  return bytesToBase64(new Uint8Array(await file.arrayBuffer()));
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
