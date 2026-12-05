// F3: whether this looks like a computer, so the consent page offers to move to a phone for the finger signature and
// the selfie (D191: "On a computer, the page shows a code to open it on a phone"). A guess from the pointer only: a
// fine pointer and no touch. It only changes what the page offers first; the computer's camera stays one tap away.

export interface PointerSignals {
  readonly finePointer: boolean;
  readonly touchPoints: number;
}

export function looksLikeComputer(signals: PointerSignals): boolean {
  return signals.finePointer && signals.touchPoints === 0;
}

export function pointerSignals(): PointerSignals {
  if (typeof window === 'undefined') return { finePointer: false, touchPoints: 1 };
  return {
    finePointer: typeof window.matchMedia === 'function' && window.matchMedia('(pointer: fine)').matches && !window.matchMedia('(any-pointer: coarse)').matches,
    touchPoints: typeof navigator === 'undefined' ? 0 : navigator.maxTouchPoints,
  };
}

/** Why the camera did not start, from the error getUserMedia gives. */
export type CameraProblem = 'denied' | 'none' | 'failed';

export function cameraProblem(error: unknown): CameraProblem {
  const name = typeof error === 'object' && error !== null && 'name' in error ? String(error.name) : '';
  if (name === 'NotAllowedError' || name === 'SecurityError' || name === 'PermissionDeniedError') return 'denied';
  if (name === 'NotFoundError' || name === 'OverconstrainedError' || name === 'DevicesNotFoundError' || name === 'NoCamera') return 'none';
  return 'failed';
}

/** The centre square of a camera frame: the selfie is square, like the outline she centres her face in. */
export function selfieCrop(width: number, height: number): { x: number; y: number; side: number } {
  const side = Math.max(1, Math.min(width, height));
  return { x: Math.floor((width - side) / 2), y: Math.floor((height - side) / 2), side };
}

/** The selfie is at most 720 px square and 400 KB: enough to know a face, small enough to seal with the signature. */
export const SELFIE_SIDE = 720;
export const MAX_SELFIE_BYTES = 400 * 1024;
