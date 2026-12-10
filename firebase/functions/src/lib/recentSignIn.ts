// SEC-07 (D347): a stolen session (an ID token copied off a phone) must not be able to replace her keys. A key change
// asks for a sign-in made in the last few minutes; the app answers RECENT_SIGN_IN_REQUIRED with a fresh Sign in with
// Apple and calls again.

import type { CallContext } from '../app/UseCase.js';
import { RECENT_SIGN_IN_SECONDS } from '../config/limits.js';
import { AppError } from './errors.js';

/** Throws RECENT_SIGN_IN_REQUIRED unless the caller signed in at most `RECENT_SIGN_IN_SECONDS` before `now`. */
export function requireRecentSignIn(ctx: CallContext, now: number): void {
  const signedInAt = ctx.authTime;
  if (signedInAt === undefined || now - signedInAt > RECENT_SIGN_IN_SECONDS * 1000) {
    throw new AppError('RECENT_SIGN_IN_REQUIRED');
  }
}
