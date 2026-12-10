import { createHash, generateKeyPairSync } from 'node:crypto';

import { keyRequestCommitment } from '../../src/lib/keyRequests.js';

// D348, the app side of a key request as a reference for W6 and the tests: the server never computes the 6 digits.

const NUMBER_TAG = 'BelloHub key request number v1';

const raw = (value: string): Buffer => Buffer.from(value, 'base64url');

/**
 * The 6 digits both devices show: SHA-256(tag ‖ requestId (36 ASCII) ‖ commitment ‖ publicKey ‖ nonce ‖ approverNonce),
 * the first 4 bytes as a big-endian unsigned integer, modulo 1 000 000, zero-padded.
 */
export function approvalNumber(requestId: string, commitment: string, publicKey: string, nonce: string, approverNonce: string): string {
  const digest = createHash('sha256')
    .update(NUMBER_TAG, 'ascii')
    .update(requestId, 'ascii')
    .update(raw(commitment))
    .update(raw(publicKey))
    .update(raw(nonce))
    .update(raw(approverNonce))
    .digest();
  return String(digest.readUInt32BE(0) % 1_000_000).padStart(6, '0');
}

/** What the joined device does with a revealed key: check it against the commitment IT kept at join, never a re-read one. */
export function revealMatches(keptCommitment: string, publicKey: string, nonce: string): boolean {
  return keyRequestCommitment(publicKey, nonce) === keptCommitment;
}

/** A fresh temporary X25519 key, raw 32 bytes in base64url, as the app sends it. */
export function temporaryKey(): string {
  const { publicKey } = generateKeyPairSync('x25519');
  return publicKey.export({ format: 'jwk' }).x ?? '';
}
