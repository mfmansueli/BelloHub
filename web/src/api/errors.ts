// One error type for everything the server or the network can do wrong. It carries a code and nothing else:
// no body, no token, no personal data, so it is always safe to show, log or send to an error boundary.

import type { ApiErrorCode } from './types';

export class ApiError extends Error {
  constructor(
    readonly code: ApiErrorCode,
    readonly status = 0,
    readonly retryAfterSeconds?: number,
    /** WEB-05: on an expired (or, W8c, cancelled) personal link, the professional's public address (never anything about the client). */
    readonly slug?: string,
  ) {
    super(code);
    this.name = 'ApiError';
  }
}

/**
 * The server's stable codes (API.md section 3, `error.message`) mapped onto the page's vocabulary. The page branches
 * on the code, never on the HTTP status (the callable protocol picks the status).
 */
const SERVER_CODES: Readonly<Record<string, ApiErrorCode>> = {
  INVALID_ARGUMENT: 'invalidInput',
  UNAUTHENTICATED: 'appCheck',
  APP_CHECK_REQUIRED: 'appCheck',
  FORBIDDEN: 'notAllowed',
  NOT_FOUND: 'notFound',
  TOKEN_EXPIRED: 'expired',
  RATE_LIMITED: 'rateLimited',
  // The proof is missing, wrong, used, expired or for another contact: she needs a new code.
  VERIFICATION_FAILED: 'codeExpired',
  VERIFICATION_REQUIRED: 'verificationRequired',
  INVALID_CODE: 'codeInvalid',
  NOT_ALLOWED: 'notAllowed',
  // The page sends `acceptLateWarning` whenever its view says the cancellation is late; this only happens when the
  // free window closed between the load and the tap, so "not available any more" is the honest message.
  CONFIRMATION_REQUIRED: 'notAllowed',
  BOOKING_NOT_ACTIVE: 'notAllowed',
  SLUG_TAKEN: 'server',
  // A rotated inbox key: the sealed pages drop their envelope and ask for a fresh key (never a retry with the old one).
  KEY_MISMATCH: 'keyMismatch',
  PAYLOAD_TOO_LARGE: 'tooLarge',
  CONFLICT: 'server',
  // FORMS-B, a form link: past its 30 days it is expired like any personal link; one answer per link, and the envelope
  // kind always matches the link (a mismatch is the page's own bug, so it reads as a refused input).
  LINK_EXPIRED: 'expired',
  // W8c: a form link she cancelled, naming her public address like LINK_EXPIRED.
  LINK_CANCELLED: 'cancelled',
  ALREADY_ANSWERED: 'alreadyAnswered',
  KIND_MISMATCH: 'invalidInput',
  NOT_CONFIGURED: 'unavailable',
  TRY_AGAIN: 'unavailable',
  INTERNAL: 'server',
};

export function codeForServer(message: unknown): ApiErrorCode | undefined {
  return typeof message === 'string' ? SERVER_CODES[message] : undefined;
}

/** The code for an HTTP status when the body does not name one. */
export function codeForStatus(status: number): ApiErrorCode {
  switch (status) {
    case 400:
    case 422:
      return 'invalidInput';
    case 401:
      return 'appCheck';
    case 403:
      return 'notAllowed';
    case 404:
      return 'notFound';
    case 409:
      return 'server';
    case 410:
      return 'expired';
    case 413:
      return 'tooLarge';
    case 429:
      return 'rateLimited';
    case 503:
      return 'unavailable';
    default:
      return 'server';
  }
}

export function asApiError(error: unknown): ApiError {
  if (error instanceof ApiError) return error;
  return new ApiError('network');
}
