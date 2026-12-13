import { describe, expect, it } from 'vitest';

import { keyRequestCommitment } from '../../src/lib/keyRequests.js';
import { approvalNumber } from '../support/keyRequestNumber.js';

// D348: the bytes W6's Swift must reproduce. The same vector is in API.md 6.9.

const fixed = (byte: number): string => Buffer.alloc(32, byte).toString('base64url');

describe('the key request commitment and the 6 digits (D348)', () => {
  it('match the published test vector', () => {
    const commitment = keyRequestCommitment(fixed(1), fixed(2));
    expect(commitment).toBe('o9_AbWilHosGNoEP1C1ecOl-bfLiYgQdlV8LILJNNns');
    expect(approvalNumber('00000000-0000-4000-8000-000000000001', commitment, fixed(1), fixed(2), fixed(3))).toBe('878415');
  });

  it('refuses anything that is not 32 bytes', () => {
    expect(() => keyRequestCommitment('AQ', fixed(2))).toThrow();
  });
});
