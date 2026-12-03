// The data request's retry (P7.9): the same request sends the same bytes; another one is never answered with the old.

import { describe, expect, it } from 'vitest';

import type { SealedEnvelope } from '../../src/api/types';
import { KeptEnvelope } from '../../src/crypto/keptEnvelope';

const sealed = (itemId: string): SealedEnvelope => ({ v: 1, suite: 'hpke-x25519-hkdf-sha256-chacha20poly1305', keyId: 'k', kind: 'datarequest', itemId, enc: 'e', ct: 'c' });

describe('KeptEnvelope', () => {
  it('gives the envelope back only for the content it was sealed from', () => {
    const kept = new KeptEnvelope();
    expect(kept.of('a')).toBeNull();
    kept.keep('a', sealed('1'));
    expect(kept.of('a')?.itemId).toBe('1');
    expect(kept.of('b')).toBeNull();
  });

  it('a late answer to an older try never brings its envelope back', () => {
    const kept = new KeptEnvelope();
    kept.keep('b', sealed('2'));
    kept.keep('a', sealed('1'));
    expect(kept.of('b')).toBeNull();
    kept.keep('b', sealed('3'));
    kept.keep('a', null);
    expect(kept.of('b')?.itemId).toBe('3');
    kept.keep('b', null);
    expect(kept.of('b')).toBeNull();
  });
});
