// What a failed send means for the person who wrote the answers, for her own form and the health form. "Try again" is
// said only when trying again can work; everything else says what happened and how to reach the professional.

import { ApiError } from '../../api/errors';
import { SealError } from '../../crypto/envelope';

/** Why a link stopped working: unknown, cancelled by her (W8c), past its time, or (a booking's link) its visit is not on. */
export type LinkEnd = 'gone' | 'cancelled' | 'expired' | 'notActive';

export type SendOutcome =
  /** No connection, a busy server: the same answers can go through later. */
  | { readonly kind: 'retry'; readonly error: ApiError }
  /** The answers cannot be sealed to a key of hers. */
  | { readonly kind: 'key' }
  /** The link already took an answer. */
  | { readonly kind: 'answered' }
  | { readonly kind: 'ended'; readonly end: LinkEnd }
  /** The server will refuse these answers every time. */
  | { readonly kind: 'refused' };

export function sendOutcome(error: unknown, link: 'booking' | 'form'): SendOutcome {
  if (error instanceof SealError) return { kind: 'key' };
  if (!(error instanceof ApiError)) return { kind: 'retry', error: new ApiError('network') };
  switch (error.code) {
    case 'keyMismatch':
      return { kind: 'key' };
    case 'alreadyAnswered':
      return { kind: 'answered' };
    case 'notFound':
      return { kind: 'ended', end: 'gone' };
    case 'cancelled':
      return { kind: 'ended', end: 'cancelled' };
    case 'expired':
      return { kind: 'ended', end: 'expired' };
    case 'notAllowed':
      // A booking's link says this when the visit was cancelled or declined; a form link never does.
      return link === 'booking' ? { kind: 'ended', end: 'notActive' } : { kind: 'refused' };
    case 'invalidInput':
    case 'tooLarge':
    case 'appCheck':
      return { kind: 'refused' };
    default:
      return { kind: 'retry', error };
  }
}
