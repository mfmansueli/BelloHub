// F3, the client's side of a photo or file request (forms-documents plan, section C). These are the page's own shapes
// for its steps; the wire shapes (the published request, the sealed item) are F1's (customForm.ts, payload.ts), and
// the page maps one onto the other where it wires the steps in.

/** The app's three purposes (Before, Progress, After): where the photos land in her record. */
export type PhotoPurpose = 'before' | 'progress' | 'after';

export interface PhotoRequest {
  readonly id: string;
  /** What to photograph, in her words ("Face photos"). */
  readonly text: string;
  /** Her optional explanation ("Front and both profiles, in daylight"). */
  readonly details: string;
  readonly purpose: PhotoPurpose;
  /** How many photos she asks for, 1 to 6. */
  readonly count: number;
  readonly isRequired: boolean;
  /** "Show photo tips": a line with the page's own tip under her words. */
  readonly showTips: boolean;
  /** What each photo shows, in her form's words ("From the front", "Left side"); empty when the form names none. */
  readonly labels: readonly string[];
}

export interface FileRequest {
  readonly id: string;
  /** What file to send, in her words ("Recent test results"). */
  readonly text: string;
  readonly details: string;
  /** At most this many files, 1 to 3. */
  readonly count: number;
  readonly isRequired: boolean;
}

/** One photo as it leaves this browser: smaller, re-encoded (no location, no camera data), in memory only. */
export interface PickedPhoto {
  /** A new random id: the sealed item's id, so the app can tell which ones arrived. */
  readonly id: string;
  readonly requestId: string;
  readonly dataUrl: string;
  /** The JPEG as base64, without the `data:` prefix. */
  readonly base64: string;
  readonly width: number;
  readonly height: number;
  readonly bytes: number;
}

/** One file: a PDF as chosen, or a picture re-encoded like a photo. */
export interface PickedFile {
  readonly id: string;
  readonly requestId: string;
  /** The file's own name, shown to her and kept with the file. */
  readonly name: string;
  readonly kind: 'pdf' | 'image';
  readonly mime: 'application/pdf' | 'image/jpeg';
  readonly base64: string;
  readonly bytes: number;
  /** A preview for a picture; none for a PDF. */
  readonly dataUrl?: string;
}
