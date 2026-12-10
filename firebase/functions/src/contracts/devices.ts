// Her devices and the key requests of multi-device step 6 (API.md 6.6 and 6.9, D345, D346).

import { z } from 'zod';

import { Instant, Uuid } from './common.js';

/**
 * An Apple model identifier (`iPhone16,1`, `iPad13,4`; `arm64` or `x86_64` in the Simulator), never a name she typed:
 * it is shown on her approval sheet, so a session holder cannot put words there (D346). The app maps it to a name.
 */
export const DeviceModel = z.string().regex(/^(?:[A-Za-z]{2,20}\d{1,3},\d{1,3}|arm64|x86_64)$/);

/** 32 bytes, base64url without padding: 43 characters, the last one carrying 4 bits. Kept and returned byte for byte. */
export const Bytes32 = z.string().regex(/^[A-Za-z0-9_-]{42}[AEIMQUYcgkosw048]$/);

/** A raw X25519 public key: exactly 32 bytes. */
export const X25519PublicKey = Bytes32;

/**
 * D348: what the new device sends first, SHA-256("BelloHub key request commitment v1" ‖ publicKey ‖ nonce), 32 bytes. It
 * fixes the key and the device's random value before her other device adds its own, so nobody (our server included)
 * can pick a key after seeing that value and make the 6 digits match.
 */
export const KeyRequestCommitment = Bytes32;

/** D348: a device's fresh random value for one request: 32 bytes from a secure generator. */
export const KeyRequestNonce = Bytes32;

/**
 * The vault seed sealed to the asking device's public key (HPKE, the suite of docs/06 section 3.1). It carries the 32-byte
 * seed and nothing else (48 bytes of ciphertext with the tag), so 256 characters is room for a version byte and no more:
 * no record can travel this way (D346).
 */
export const KeyEnvelopeSchema = z.strictObject({
  v: z.literal(1),
  suite: z.literal('hpke-x25519-hkdf-sha256-chacha20poly1305'),
  enc: z.string().regex(/^[A-Za-z0-9_-]{43}$/),
  ct: z.string().regex(/^[A-Za-z0-9_-]{22,256}$/)
});

/** The account's seed fingerprint (D346, plan option A): a SHA-256 the app computes from the seed, lower-case hex. */
export const SeedFingerprint = z.string().regex(/^[0-9a-f]{64}$/);

export const KeyRequestStatus = z.enum(['pending', 'approved', 'refused', 'expired']);

export const removeDevice = {
  input: z.strictObject({ deviceId: Uuid }),
  output: z.strictObject({ ok: z.literal(true) })
};

export const createKeyRequest = {
  input: z.strictObject({ deviceId: Uuid, commitment: KeyRequestCommitment, model: DeviceModel }),
  output: z.strictObject({ requestId: Uuid, expiresAt: Instant })
};

/** D348: her other device adds its random value; the first device to join is the only one that can approve. */
export const joinKeyRequest = {
  input: z.strictObject({ requestId: Uuid, deviceId: Uuid, nonce: KeyRequestNonce }),
  output: z.strictObject({ ok: z.literal(true) })
};

/** D348: the asking device reveals its key and random value, once her other device joined. Checked against the commitment. */
export const revealKeyRequest = {
  input: z.strictObject({ requestId: Uuid, deviceId: Uuid, publicKey: X25519PublicKey, nonce: KeyRequestNonce }),
  output: z.strictObject({ ok: z.literal(true) })
};

/** One open request, as her other devices see it (K7). */
export const PendingKeyRequest = z.strictObject({
  requestId: Uuid,
  deviceId: Uuid,
  model: DeviceModel,
  /** How the asking device signed in, from its ID token: `apple.com`, `phone` or `other`. */
  signedInWith: z.enum(['apple.com', 'phone', 'other']),
  commitment: KeyRequestCommitment,
  /** The device that joined (D348): only it can approve; another device shows "answered elsewhere" and can still refuse. */
  joinedBy: Uuid.optional(),
  /** Once revealed (D348): the asking device's key and random value, to check against the commitment the joined device kept. */
  publicKey: X25519PublicKey.optional(),
  nonce: KeyRequestNonce.optional(),
  createdAt: Instant,
  expiresAt: Instant
});

export const getKeyRequests = {
  input: z.strictObject({ deviceId: Uuid }),
  output: z.strictObject({ requests: z.array(PendingKeyRequest) })
};

export const getKeyRequest = {
  input: z.strictObject({ requestId: Uuid, deviceId: Uuid }),
  /** `approverNonce` once her other device joined (D348): the asking device reveals only after it has it. */
  output: z.strictObject({ status: KeyRequestStatus, expiresAt: Instant, approverNonce: KeyRequestNonce.optional(), envelope: KeyEnvelopeSchema.optional() })
};

export const answerKeyRequest = {
  /** `envelope` comes with `approve` and never with `refuse`. */
  input: z
    .strictObject({ requestId: Uuid, deviceId: Uuid, answer: z.enum(['approve', 'refuse']), envelope: KeyEnvelopeSchema.optional() })
    .refine((value) => (value.answer === 'approve') === (value.envelope !== undefined), { path: ['envelope'] }),
  output: z.strictObject({ status: z.enum(['approved', 'refused']) })
};

export const setSeedFingerprint = {
  input: z.strictObject({ fingerprint: SeedFingerprint, replace: z.boolean().optional() }),
  output: z.strictObject({ fingerprint: SeedFingerprint })
};
