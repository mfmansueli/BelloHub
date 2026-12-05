// Which of the eight gradient pairs an avatar wears (D159): the same stable hash as the app (`AvatarPalette.pair`), so
// one id has one color on every visit and every device.

/** In the order of `AvatarPalette`; the names of the tokens (`--avatar-violet-blue-start`). */
export const AVATAR_PAIRS = ['violet-blue', 'red-plum', 'teal-blue', 'amber-red', 'plum-violet', 'green-teal', 'slate-blue', 'mauve-amber'] as const;

export type AvatarPair = (typeof AVATAR_PAIRS)[number];

/**
 * FNV-1a over the UTF-8 bytes. The app's is 64 bits long; eight pairs only need its lowest bits, and those are the same
 * in the low half of the numbers, which JavaScript multiplies exactly.
 */
export function avatarPair(id: string): AvatarPair {
  let hash = 0x84222325;
  for (const byte of new TextEncoder().encode(id)) hash = Math.imul(hash ^ byte, 0x1b3);
  return AVATAR_PAIRS[(hash >>> 0) % AVATAR_PAIRS.length] ?? AVATAR_PAIRS[0];
}
