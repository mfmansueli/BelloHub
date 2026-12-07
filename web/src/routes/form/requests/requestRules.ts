// F3: the rules of the photo and file steps, pure (forms-documents plan, section C and the photos canvas "Rules and
// limits"). How many a request takes, what still stops her, which files are accepted, and when the authorization box
// shows. Nothing here reads a file or sends anything.

import { REQUEST_LIMITS, requestProblem } from '../customForm';
import type { FileRequest, PhotoRequest, PickedFile, PickedPhoto } from './types';

/** A photo is made smaller in the browser before it is sealed: at most this many pixels on its longest side. */
export const PHOTO_LONGEST_SIDE = REQUEST_LIMITS.photoSide;
/** Photos per request and files per request (F1's `REQUEST_LIMITS`, the app's and the server's numbers). */
export const PHOTO_COUNT = { min: 1, max: REQUEST_LIMITS.photoCount } as const;
export const FILE_COUNT = { min: 1, max: REQUEST_LIMITS.fileCount } as const;
/** Each file at most 10 MB, and at most 10 photos and files in one form. */
export const MAX_FILE_BYTES = REQUEST_LIMITS.fileBytes;
export const MAX_ITEMS_PER_FORM = REQUEST_LIMITS.itemsPerForm;

export function clampCount(count: number, limits: { readonly min: number; readonly max: number }): number {
  if (!Number.isFinite(count)) return limits.min;
  return Math.min(limits.max, Math.max(limits.min, Math.round(count)));
}

/** Why a request still stops "Continue". */
export type RequestProblem = 'photos' | 'files';

/**
 * A request's count is a ceiling ("up to 3"): a required one needs one photo or file, an optional one none. The rule is
 * F1's `requestProblem` (the app's `FormRequestRules` says the same); these only read it for the steps' shapes.
 */
export function photoProblem(request: PhotoRequest, photos: readonly PickedPhoto[]): RequestProblem | null {
  return requestProblem({ id: request.id, text: request.text, kind: 'photo', isRequired: request.isRequired, options: [] }, photos.length) === null ? null : 'photos';
}

export function fileProblem(request: FileRequest, files: readonly PickedFile[]): RequestProblem | null {
  return requestProblem({ id: request.id, text: request.text, kind: 'file', isRequired: request.isRequired, options: [] }, files.length) === null ? null : 'files';
}

/** How many more she may add to this request. */
export function photoRoom(request: PhotoRequest, photos: readonly PickedPhoto[]): number {
  return Math.max(0, clampCount(request.count, PHOTO_COUNT) - photos.length);
}

export function fileRoom(request: FileRequest, files: readonly PickedFile[]): number {
  return Math.max(0, clampCount(request.count, FILE_COUNT) - files.length);
}

/** What she picked, cut to the room left: a fifth photo from a multiple pick is not taken. */
export function takeRoom<T>(picked: readonly T[], room: number): { readonly taken: readonly T[]; readonly left: number } {
  return { taken: picked.slice(0, Math.max(0, room)), left: Math.max(0, picked.length - Math.max(0, room)) };
}

/** What a chosen file is, from its type or (when the browser gives none, as for HEIC) its name. */
export type FileVerdict = { readonly kind: 'pdf' | 'image' } | { readonly refused: 'type' | 'size' };

const IMAGE_TYPES = new Set(['image/jpeg', 'image/png', 'image/heic', 'image/heif', 'image/webp']);
const IMAGE_NAMES = /\.(jpe?g|png|heic|heif|webp)$/i;

export function fileVerdict(file: { readonly name: string; readonly type: string; readonly size: number }): FileVerdict {
  const type = file.type.toLowerCase();
  const kind = type === 'application/pdf' || (type === '' && /\.pdf$/i.test(file.name)) ? 'pdf' : IMAGE_TYPES.has(type) || (type === '' && IMAGE_NAMES.test(file.name)) ? 'image' : null;
  if (kind === null) return { refused: 'type' };
  if (file.size > MAX_FILE_BYTES) return { refused: 'size' };
  return { kind };
}

/** The `accept` list of the file picker: the same types `fileVerdict` takes. */
export const FILE_ACCEPT = 'application/pdf,.pdf,image/jpeg,image/png,image/heic,image/heif,.heic,.heif,image/webp';

/** The authorization box shows when something is about to be sent: with nothing attached there is nothing to allow. */
export function needsAuthorization(photos: readonly PickedPhoto[], files: readonly PickedFile[]): boolean {
  return photos.length + files.length > 0;
}

/** At most ten items per form, whatever the requests add up to. */
export function overFormLimit(photos: readonly PickedPhoto[], files: readonly PickedFile[]): boolean {
  return photos.length + files.length > MAX_ITEMS_PER_FORM;
}

/** "2.4 MB", "820 kB": the size in the page's language and digits (`tag` is the page's Intl tag). */
export function sizeText(bytes: number, tag: string): string {
  const unit = (value: number, name: 'megabyte' | 'kilobyte', digits: number): string =>
    new Intl.NumberFormat(tag, { style: 'unit', unit: name, unitDisplay: 'short', maximumFractionDigits: digits }).format(value);
  return bytes >= 1024 * 1024 ? unit(bytes / (1024 * 1024), 'megabyte', 1) : unit(Math.max(1, Math.round(bytes / 1024)), 'kilobyte', 0);
}
