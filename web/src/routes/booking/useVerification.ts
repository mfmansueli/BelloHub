// One verification attempt for the page: start (send the e-mail code), count down to "send a new code", confirm.
// Shared by the booking flow (Bk-6) and "Find my appointment" (Bk-11). D46: e-mail code only, straight through our own
// API (API.md 5.5 and 5.6); no SDK, no third-party script.

import { useCallback, useEffect, useRef, useState } from 'preact/hooks';

import { api } from '../../api/client';
import { ApiError } from '../../api/errors';
import type { VerificationProof } from '../../api/types';
import type { LocaleId } from '../../lib/locales';

export type VerificationStatus = 'sending' | 'sent' | 'failed';

export interface VerificationControls {
  readonly status: VerificationStatus;
  /** Seconds until a new code may be requested; 0 when she may ask now. */
  readonly seconds: number;
  readonly error: ApiError | null;
  readonly confirming: boolean;
  /** How many times she asked for a new code (the first e-mail goes out on its own). */
  readonly resends: number;
  readonly send: () => void;
  readonly confirm: (code: string) => Promise<VerificationProof | null>;
}

interface Options {
  readonly email: string;
  readonly slug: string;
  readonly locale: LocaleId;
  readonly purpose: 'booking' | 'find';
  /** Booking only: the server stretches the hold under this key to the code's life (API.md 5.5). */
  readonly holdKey?: string;
}

/** The first code's answer, sent by the step before (Bk-5 "Send verification code", Bk-11 "Send code"). */
type FirstSend =
  | { readonly status: 'sent'; readonly seconds: number }
  | { readonly status: 'failed'; readonly seconds: number; readonly error: ApiError };

// WEB-2 (2026-11-29): the button that names the action sends the code itself and stays busy until the answer, then the
// code step opens with that answer instead of sending again. In memory only: a reload of the code step sends anew.
const firstSends = new Map<string, FirstSend & { readonly at: number }>();
const firstSendKey = (purpose: Options['purpose'], email: string): string => `${purpose}|${email.trim().toLowerCase()}`;

/** Sends the first code and keeps its answer for the code step; never throws (a failure is shown there). */
export async function sendFirstCode({ email, slug, locale, purpose, holdKey }: Options): Promise<FirstSend> {
  let result: FirstSend;
  try {
    const response = await api.sendEmailCode({ slug, email, locale, purpose, ...(holdKey === undefined ? {} : { holdKey }) });
    result = { status: 'sent', seconds: response.resendAfterSeconds };
  } catch (failure) {
    const error = failure instanceof ApiError ? failure : new ApiError('network');
    result = { status: 'failed', seconds: error.retryAfterSeconds ?? 0, error };
  }
  firstSends.set(firstSendKey(purpose, email), { ...result, at: Date.now() });
  return result;
}

/** The kept answer for this address, once; its countdown has run on since it was kept. */
function takeFirstSend(purpose: Options['purpose'], email: string): FirstSend | null {
  const key = firstSendKey(purpose, email);
  const kept = firstSends.get(key);
  if (kept === undefined) return null;
  firstSends.delete(key);
  const seconds = Math.max(0, kept.seconds - Math.floor((Date.now() - kept.at) / 1000));
  return kept.status === 'sent' ? { status: 'sent', seconds } : { status: 'failed', seconds, error: kept.error };
}

/** Restarts (and sends again) whenever `email` changes, unless the step before already sent this address's code. */
export function useVerification({ email, slug, locale, purpose, holdKey }: Options): VerificationControls {
  const [handed] = useState(() => takeFirstSend(purpose, email));
  const [status, setStatus] = useState<VerificationStatus>(handed?.status ?? 'sending');
  const [seconds, setSeconds] = useState(handed?.seconds ?? 0);
  const [error, setError] = useState<ApiError | null>(handed?.status === 'failed' ? handed.error : null);
  const [confirming, setConfirming] = useState(false);
  const [resends, setResends] = useState(0);
  const attempt = useRef<symbol | null>(null);
  // One request at a time: a second tap (or Enter) while one is on its way does nothing.
  const sending = useRef(false);
  const verifying = useRef(false);
  const firstEmail = useRef<string | null>(handed === null ? null : email);

  const deliver = useCallback((): void => {
    if (email === '' || sending.current) return;
    sending.current = true;
    setStatus('sending');
    setError(null);
    const next = Symbol('attempt');
    attempt.current = next;
    api.sendEmailCode({ slug, email, locale, purpose, ...(holdKey === undefined ? {} : { holdKey }) }).then(
      (response) => {
        sending.current = false;
        if (attempt.current !== next) return;
        setStatus('sent');
        setSeconds(response.resendAfterSeconds);
      },
      (failure: unknown) => {
        sending.current = false;
        if (attempt.current !== next) return;
        setStatus('failed');
        setError(failure instanceof ApiError ? failure : new ApiError('network'));
        if (failure instanceof ApiError && failure.retryAfterSeconds !== undefined) setSeconds(failure.retryAfterSeconds);
      },
    );
  }, [email, slug, locale, purpose, holdKey]);

  // A new address starts over: the first code goes out by itself and the resend count is reset.
  useEffect(() => {
    setResends(0);
    // The step before sent this address's code: show its answer, do not send a second e-mail.
    if (firstEmail.current === email) {
      firstEmail.current = null;
      return;
    }
    deliver();
  }, [deliver, email]);

  const send = useCallback((): void => {
    setResends((value) => value + 1);
    deliver();
  }, [deliver]);

  useEffect(() => {
    if (seconds <= 0) return;
    const timer = window.setTimeout(() => {
      setSeconds((value) => Math.max(0, value - 1));
    }, 1000);
    return () => {
      window.clearTimeout(timer);
    };
  }, [seconds]);

  const confirm = useCallback(async (code: string): Promise<VerificationProof | null> => {
    if (verifying.current) return null;
    verifying.current = true;
    setConfirming(true);
    setError(null);
    try {
      return { method: 'email', proof: await api.verifyEmailCode({ email, code, slug, purpose }) };
    } catch (failure) {
      setError(failure instanceof ApiError ? failure : new ApiError('network'));
      return null;
    } finally {
      verifying.current = false;
      setConfirming(false);
    }
  }, [email, slug, purpose]);

  return { status, seconds, error, confirming, resends, send, confirm };
}
