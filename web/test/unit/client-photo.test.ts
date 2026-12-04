// @vitest-environment jsdom
// @vitest-environment-options { "url": "http://localhost/" }
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

import type { InboxKey } from '../../src/api/types';
import { PAYLOAD_LIMITS, paddingUnit } from '../../src/crypto/envelope';
import { framePlaintext, sealPayload } from '../../src/crypto/seal';
import { decodeBase64Url } from '../../src/lib/base64url';
import { AVATAR_SIDE, MAX_AVATAR_BASE64, MAX_AVATAR_BYTES, PhotoError, centreSquare, stripJpegMetadata } from '../../src/lib/image';
import { firstSegment, linkSaysPhotoKnown, rememberPhotoSent, shouldAskForPhoto, slugKey } from '../../src/lib/photoAsk';
import { openEnvelope } from '../support/open';

// D177: the client's photo of herself after booking. It is sealed like the health form (kind `avatar`), small enough
// to stay in Firestore, and the page asks for it at most once per device and never when the app's link says the
// professional already has one.

interface Recipient {
  privateKey: string;
  publicKey: string;
  keyId: string;
}

// Read from the package folder (vitest runs in web/): under jsdom, import.meta.url is not a file URL.
const vectors = JSON.parse(readFileSync('test/vectors/inbox-v1.json', 'utf8')) as { recipients: Record<string, Recipient> };
const recipient = vectors.recipients['r1'] as Recipient;
const key: InboxKey = { keyId: recipient.keyId, alg: 'hpke-v1', pub: recipient.publicKey };
/** The server's cap on the decoded ciphertext of an avatar (firebase/functions/src/config/limits.ts, + 1 KB slack). */
const SERVER_CAP = 192 * 1024 + 1024;
const INLINE = 200 * 1024;

function payload(photoJpeg: string): object {
  return { schema: 1, bookingId: 'bk_7Hq2xkP9', photoJpeg, submittedAt: '2026-12-05T17:00:00.000Z' };
}

/** A Storage kept in a Map. Node 26 puts its own `localStorage` (undefined without a file) over jsdom's. */
function memoryStorage(): Storage & { entries(): [string, string][] } {
  const items = new Map<string, string>();
  return {
    get length() {
      return items.size;
    },
    key: (index: number) => [...items.keys()][index] ?? null,
    getItem: (name: string) => items.get(name) ?? null,
    setItem: (name: string, value: string) => {
      items.set(name, value);
    },
    removeItem: (name: string) => {
      items.delete(name);
    },
    clear: () => {
      items.clear();
    },
    entries: () => [...items.entries()],
  };
}

let local = memoryStorage();
let session = memoryStorage();

function useStorage(localArea: Storage, sessionArea: Storage): void {
  Object.defineProperty(window, 'localStorage', { value: localArea, configurable: true });
  Object.defineProperty(window, 'sessionStorage', { value: sessionArea, configurable: true });
}

beforeEach(() => {
  local = memoryStorage();
  session = memoryStorage();
  useStorage(local, session);
});

afterEach(() => {
  window.history.replaceState(null, '', '/');
  vi.resetModules();
});

describe('the sealed photo (kind avatar)', () => {
  it('pads to 16 KiB blocks, like a check-in with a photo', () => {
    expect(paddingUnit('avatar', false)).toBe(16 * 1024);
    expect(paddingUnit('avatar', true)).toBe(16 * 1024);
    const framed = framePlaintext({ kind: 'avatar', payload: payload('/9j/4AAQ'), inboxKey: key });
    expect(framed.length % (16 * 1024)).toBe(0);
  });

  it('keeps the largest photo the page makes under the server cap and in Firestore', async () => {
    expect(MAX_AVATAR_BASE64).toBe(160_000);
    expect(MAX_AVATAR_BASE64 * 0.75).toBeLessThanOrEqual(MAX_AVATAR_BYTES);
    const largest = 'A'.repeat(MAX_AVATAR_BASE64);
    const framed = framePlaintext({ kind: 'avatar', payload: payload(largest), inboxKey: key });
    expect(framed.length).toBeLessThanOrEqual(PAYLOAD_LIMITS.avatar);

    const envelope = await sealPayload({ kind: 'avatar', payload: payload(largest), inboxKey: key, hasPhoto: true });
    const size = decodeBase64Url(envelope.ct).length;
    expect(size).toBeLessThanOrEqual(SERVER_CAP);
    expect(size).toBeLessThan(INLINE);
  });

  it('opens on her side as exactly what the page built, and only as an avatar', async () => {
    const built = payload('/9j/4AAQSkZJRgABAQ');
    const envelope = await sealPayload({ kind: 'avatar', payload: built, inboxKey: key, hasPhoto: true });
    expect(envelope.kind).toBe('avatar');

    const text = await openEnvelope(envelope, decodeBase64Url(recipient.privateKey));
    const opened = JSON.parse(text) as Record<string, unknown>;
    expect(opened).toMatchObject(built);
    expect(Object.keys(opened).sort()).toEqual(['_pad', 'bookingId', 'photoJpeg', 'schema', 'submittedAt']);
    // The AAD names the kind: the same bytes filed as another kind do not open.
    await expect(openEnvelope({ ...envelope, kind: 'checkin' }, decodeBase64Url(recipient.privateKey))).rejects.toBeDefined();
  });

  it('refuses a photo bigger than the cap of its kind', async () => {
    await expect(sealPayload({ kind: 'avatar', payload: payload('A'.repeat(PAYLOAD_LIMITS.avatar)), inboxKey: key })).rejects.toMatchObject({ reason: 'tooLarge' });
  });
});

describe('the centre square', () => {
  it('takes the largest square in the middle of a portrait, a landscape and a square picture', () => {
    expect(centreSquare(3024, 4032)).toEqual({ x: 0, y: 504, side: 3024 });
    expect(centreSquare(4032, 3024)).toEqual({ x: 504, y: 0, side: 3024 });
    expect(centreSquare(400, 400)).toEqual({ x: 0, y: 0, side: 400 });
    expect(centreSquare(1, 3)).toEqual({ x: 0, y: 1, side: 1 });
    expect(AVATAR_SIDE).toBe(400);
  });
});

describe('no metadata in the JPEG', () => {
  const segment = (marker: number, body: string): number[] => {
    const bytes = [...new TextEncoder().encode(body)];
    return [0xff, marker, (bytes.length + 2) >> 8, (bytes.length + 2) & 0xff, ...bytes];
  };
  const SCAN = [0xff, 0xda, 0x00, 0x02, 0x11, 0x22, 0x33, 0xff, 0xd9];

  it('drops EXIF, XMP, colour profiles and comments, and keeps the JFIF header and the picture', () => {
    const jpeg = Uint8Array.from([
      0xff, 0xd8,
      ...segment(0xe0, 'JFIF'),
      ...segment(0xe1, 'Exif GPS 23.5S 46.6W iPhone'),
      ...segment(0xe2, 'ICC_PROFILE'),
      ...segment(0xed, 'Photoshop 3.0'),
      ...segment(0xfe, 'a comment'),
      ...segment(0xdb, 'quant'),
      ...SCAN,
    ]);

    const stripped = stripJpegMetadata(jpeg);

    expect([...stripped]).toEqual([0xff, 0xd8, ...segment(0xe0, 'JFIF'), ...segment(0xdb, 'quant'), ...SCAN]);
    expect(new TextDecoder('latin1').decode(stripped)).not.toContain('GPS');
  });

  it('refuses bytes that are not a JPEG', () => {
    expect(() => stripJpegMetadata(Uint8Array.from([0x89, 0x50, 0x4e, 0x47]))).toThrow(PhotoError);
  });
});

describe('asking only once', () => {
  const hashOf = (slug: string): string => createHash('sha256').update(slug).digest('hex').slice(0, 12);

  it('reads the hint of the app\'s link and the page of a path', () => {
    expect(linkSaysPhotoKnown('?f=1')).toBe(true);
    expect(linkSaysPhotoKnown('?offer=abc&f=1')).toBe(true);
    expect(linkSaysPhotoKnown('?f=0')).toBe(false);
    expect(linkSaysPhotoKnown('')).toBe(false);
    expect(firstSegment('/Maria/booked')).toBe('maria');
    expect(firstSegment('/')).toBe('');
  });

  it('keys the storage by the first 12 hex digits of SHA-256 of the address', async () => {
    expect(await slugKey('maria')).toBe(hashOf('maria'));
  });

  it('asks by default, and not again on this device once a photo was sent to that page', async () => {
    expect(await shouldAskForPhoto('maria')).toBe(true);

    await rememberPhotoSent('maria');

    expect(await shouldAskForPhoto('maria')).toBe(false);
    expect(await shouldAskForPhoto('ana-lima')).toBe(true);
    // Only "1" under the hashed address: no name, no phone, no photo, not even the address itself.
    expect(local.entries()).toEqual([[`bh.photoSent.${hashOf('maria')}`, '1']]);
  });

  it('does not ask when the link from her app carried f=1, also after a reload of that tab', async () => {
    window.history.replaceState(null, '', '/maria?f=1');
    const fresh = await import('../../src/lib/photoAsk');

    expect(await fresh.shouldAskForPhoto('maria')).toBe(false);
    expect(await fresh.shouldAskForPhoto('ana-lima')).toBe(true);
    expect(session.entries()).toEqual([[`bh.photoKnown.${hashOf('maria')}`, '1']]);

    // A reload of the confirmation has no query any more: the tab still knows.
    window.history.replaceState(null, '', '/maria/booked');
    vi.resetModules();
    const reloaded = await import('../../src/lib/photoAsk');
    expect(await reloaded.shouldAskForPhoto('maria')).toBe(false);
    expect(local.length).toBe(0);
  });

  it('still asks when the browser keeps no storage (in-app browsers, private windows)', async () => {
    const blocked = Object.assign(memoryStorage(), {
      getItem: (): string | null => {
        throw new Error('blocked');
      },
      setItem: (): void => {
        throw new Error('blocked');
      },
    });
    useStorage(blocked, blocked);

    await rememberPhotoSent('maria');

    expect(await shouldAskForPhoto('maria')).toBe(true);
  });
});
