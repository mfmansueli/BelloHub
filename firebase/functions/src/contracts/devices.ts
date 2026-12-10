// Her devices and the key requests of multi-device step 6 (API.md 6.6 and 6.9, D345, D346).

import { z } from 'zod';

import { Instant, Uuid } from './common.js';

/**
 * An Apple model identifier (`iPhone16,1`, `iPad13,4`; `arm64` or `x86_64` in the Simulator), never a name she typed:
 * it is shown on her approval sheet, so a session holder cannot put words there (D346). The app maps it to a name.
 */
export const DeviceModel = z.string().regex(/^(?:[A-Za-z]{2,20}\d{1,3},\d{1,3}|arm64|x86_64)$/);

/** A raw X25519 public key, base64url without padding: exactly 32 bytes. Kept and returned byte for byte. */
export const X25519PublicKey = z.string().regex(/^[A-Za-z0-9_-]{42}[AEIMQUYcgkosw048]$/);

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
  input: z.strictObject({ deviceId: Uuid, publicKey: X25519PublicKey, model: DeviceModel }),
  output: z.strictObject({ requestId: Uuid, expiresAt: Instant })
};

/** One open request, as her other devices see it (K7). */
export const PendingKeyRequest = z.strictObject({
  requestId: Uuid,
  deviceId: Uuid,
  model: DeviceModel,
  /** How the asking device signed in, from its ID token: `apple.com`, `phone` or `other`. */
  signedInWith: z.enum(['apple.com', 'phone', 'other']),
  publicKey: X25519PublicKey,
  createdAt: Instant,
  expiresAt: Instant
});

export const getKeyRequests = {
  input: z.strictObject({ deviceId: Uuid }),
  output: z.strictObject({ requests: z.array(PendingKeyRequest) })
};

export const getKeyRequest = {
  input: z.strictObject({ requestId: Uuid, deviceId: Uuid }),
  output: z.strictObject({ status: KeyRequestStatus, expiresAt: Instant, envelope: KeyEnvelopeSchema.optional() })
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
