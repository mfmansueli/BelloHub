// Seal, then send (docs/06 section 3.5). The only network request that carries anything a client typed into a
// sealed page is `submitSealed`, and its body is an envelope: base64url bytes, a key id, a kind and an item id.
// The sealing library is a lazy chunk: it is fetched when the form is submitted, never at page load.
//
// A failed send keeps the sealed envelope in memory so a retry sends the same bytes (the item id is single-use on
// the server); it is never written to storage.

import { api } from '../api/client';
import { ApiError } from '../api/errors';
import type { InboxKey, SealedEnvelope } from '../api/types';
import type { PayloadKind } from './envelope';

export interface SealRequest {
  readonly kind: PayloadKind;
  readonly payload: object;
  readonly inboxKey: InboxKey;
  readonly hasPhoto?: boolean;
}

export async function sealInBrowser(request: SealRequest): Promise<SealedEnvelope> {
  const { sealPayload } = await import('./seal');
  return sealPayload(request);
}

export async function sendEnvelope(token: string, envelope: SealedEnvelope, link?: 'booking' | 'form'): Promise<void> {
  await api.submitSealed(token, envelope, link);
}

/** Her inbox key as her page names it now, read past the page cache (a rotation replaced the one this page loaded). */
export async function currentInboxKey(slug: string): Promise<InboxKey> {
  api.forgetPublicPage(slug);
  return (await api.getPublicPage(slug)).inboxKey;
}

export interface SealedSend {
  readonly token: string;
  /** `form` when `token` is a form link's (FORMS-B); absent for a booking's link. */
  readonly link?: 'booking' | 'form';
  readonly kind: PayloadKind;
  /** Built only when a new envelope is sealed. */
  readonly payload: () => object;
  readonly hasPhoto?: boolean;
  /** The key the last try used (the page's key at first); null once the server refused it as no longer hers. */
  readonly inboxKey: InboxKey | null;
  /** The envelope of an earlier try with the same answers, sealed to `inboxKey`: a retry sends the same bytes. */
  readonly sealed: SealedEnvelope | null;
  /** Her current key, asked for when the server says the envelope was sealed to a key she no longer has. */
  readonly freshKey: () => Promise<InboxKey>;
  /** Called with the envelope and key of each try (envelope null once sent or useless; key null once refused). */
  readonly keep: (envelope: SealedEnvelope | null, inboxKey: InboxKey | null) => void;
}

export interface SealDeps {
  readonly seal: (request: SealRequest) => Promise<SealedEnvelope>;
  readonly send: (token: string, envelope: SealedEnvelope, link?: 'booking' | 'form') => Promise<void>;
}

const REAL: SealDeps = { seal: sealInBrowser, send: sendEnvelope };

const isKeyMismatch = (error: unknown): boolean => error instanceof ApiError && error.code === 'keyMismatch';

/**
 * WEB-09: seals and sends, and survives a key rotation. When the server answers `keyMismatch` (she replaced her inbox
 * key after this page loaded), the page asks for her current key, seals the same answers to it and sends once more,
 * without a reload and without the client typing anything again. Bytes sealed to a refused key are never sent again,
 * and a later try starts from her current key. Only when her page still names the refused key, or the new envelope
 * is refused too, does the `keyMismatch` reach the page (then "please message her" is the honest way out).
 */
export async function sealAndSend(request: SealedSend, deps: SealDeps = REAL): Promise<void> {
  const sealTo = (inboxKey: InboxKey): Promise<SealedEnvelope> =>
    deps.seal({ kind: request.kind, payload: request.payload(), inboxKey, ...(request.hasPhoto === undefined ? {} : { hasPhoto: request.hasPhoto }) });
  // Sends once to `key`; a refusal of the key forgets both the bytes and the key.
  const attempt = async (key: InboxKey, sealed: SealedEnvelope | null): Promise<void> => {
    const envelope = sealed ?? (await sealTo(key));
    request.keep(envelope, key);
    try {
      await deps.send(request.token, envelope, request.link);
    } catch (error) {
      if (isKeyMismatch(error)) request.keep(null, null);
      throw error;
    }
    request.keep(null, key);
  };

  const known = request.inboxKey;
  if (known !== null) {
    try {
      await attempt(known, request.sealed);
      return;
    } catch (error) {
      if (!isKeyMismatch(error)) throw error;
    }
  }
  const fresh = await request.freshKey();
  if (known !== null && fresh.keyId === known.keyId) throw new ApiError('keyMismatch');
  await attempt(fresh, null);
}
