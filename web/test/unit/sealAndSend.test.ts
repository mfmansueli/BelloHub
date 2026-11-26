// WEB-09: a key she replaced while the page was open. The page seals to her new key and sends once more; bytes for a
// refused key are never sent again.

import { describe, expect, it } from 'vitest';

import { ApiError } from '../../src/api/errors';
import type { InboxKey, SealedEnvelope } from '../../src/api/types';
import { sealAndSend, type SealDeps, type SealedSend } from '../../src/crypto/submit';

const OLD: InboxKey = { v: 1, alg: 'X25519', pub: 'old', keyId: 'old-key' } as unknown as InboxKey;
const NEW: InboxKey = { v: 1, alg: 'X25519', pub: 'new', keyId: 'new-key' } as unknown as InboxKey;

function envelopeFor(key: InboxKey, n: number): SealedEnvelope {
  return { v: 1, suite: 'hpke-x25519-hkdf-sha256-chacha20poly1305', keyId: key.keyId, kind: 'intake', itemId: `item-${n}`, enc: 'e', ct: `ct-${n}` };
}

/** A server that accepts only envelopes for `current`, and fails the sends listed in `fail` (by order). */
function makeDeps(current: () => InboxKey, fail: Record<number, ApiError> = {}): SealDeps & { sent: SealedEnvelope[]; sealed: number } {
  const state = { sent: [] as SealedEnvelope[], sealed: 0 };
  return {
    get sent() {
      return state.sent;
    },
    get sealed() {
      return state.sealed;
    },
    seal: (request) => {
      state.sealed += 1;
      return Promise.resolve(envelopeFor(request.inboxKey, state.sealed));
    },
    send: (_token, envelope) => {
      state.sent.push(envelope);
      const forced = fail[state.sent.length];
      if (forced !== undefined) return Promise.reject(forced);
      return envelope.keyId === current().keyId ? Promise.resolve() : Promise.reject(new ApiError('keyMismatch'));
    },
  };
}

function makeRequest(overrides: Partial<SealedSend> = {}): SealedSend & { kept: [SealedEnvelope | null, InboxKey | null][] } {
  const kept: [SealedEnvelope | null, InboxKey | null][] = [];
  return {
    token: 'token-1234567890abcdef',
    kind: 'intake',
    payload: () => ({ schema: 2 }),
    inboxKey: OLD,
    sealed: null,
    freshKey: () => Promise.resolve(NEW),
    keep: (envelope, key) => {
      kept.push([envelope, key]);
    },
    kept,
    ...overrides,
  };
}

describe('sealAndSend', () => {
  it('seals once and sends once when the key is still hers', async () => {
    const deps = makeDeps(() => OLD);
    const request = makeRequest({ freshKey: () => Promise.reject(new Error('not asked')) });
    await sealAndSend(request, deps);
    expect(deps.sent.map((envelope) => envelope.keyId)).toEqual(['old-key']);
    expect(request.kept.at(-1)).toEqual([null, OLD]);
  });

  it('after a rotation it seals the same answers to her new key and sends again', async () => {
    const deps = makeDeps(() => NEW);
    const request = makeRequest();
    await sealAndSend(request, deps);
    expect(deps.sent.map((envelope) => envelope.keyId)).toEqual(['old-key', 'new-key']);
    expect(deps.sealed).toBe(2);
    expect(request.kept.at(-1)).toEqual([null, NEW]);
  });

  it('a network failure keeps the bytes for a retry of the same envelope', async () => {
    const deps = makeDeps(() => OLD, { 1: new ApiError('network') });
    const request = makeRequest();
    await expect(sealAndSend(request, deps)).rejects.toMatchObject({ code: 'network' });
    const [envelope, key] = request.kept.at(-1) ?? [null, null];
    expect(envelope?.keyId).toBe('old-key');
    expect(key).toBe(OLD);
    await sealAndSend(makeRequest({ sealed: envelope, inboxKey: key }), deps);
    expect(deps.sent[1]?.ct).toBe(deps.sent[0]?.ct);
    expect(deps.sealed).toBe(1);
  });

  it('when her page still names the refused key the page is told, and the key is dropped for the next try', async () => {
    const deps = makeDeps(() => NEW);
    const request = makeRequest({ freshKey: () => Promise.resolve(OLD) });
    await expect(sealAndSend(request, deps)).rejects.toMatchObject({ code: 'keyMismatch' });
    expect(deps.sent).toHaveLength(1);
    expect(request.kept.at(-1)).toEqual([null, null]);
  });

  it('a try after a refused key asks for her key first and never resends the old bytes', async () => {
    const deps = makeDeps(() => NEW);
    await sealAndSend(makeRequest({ inboxKey: null, sealed: envelopeFor(OLD, 99) }), deps);
    expect(deps.sent.map((envelope) => envelope.keyId)).toEqual(['new-key']);
  });

  it('a second refusal reaches the page with nothing kept', async () => {
    const NEWER: InboxKey = { ...NEW, keyId: 'newer-key' };
    const deps = makeDeps(() => NEWER);
    const request = makeRequest();
    await expect(sealAndSend(request, deps)).rejects.toMatchObject({ code: 'keyMismatch' });
    expect(deps.sent.map((envelope) => envelope.keyId)).toEqual(['old-key', 'new-key']);
    expect(request.kept.at(-1)).toEqual([null, null]);
  });
});
