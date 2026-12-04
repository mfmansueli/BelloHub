// D159: the gradient behind initials is the app's: the same eight pairs in the same order and the same stable hash, so one
// id has one color on the iPhone and on the page. Each pair is measured by scripts/check-contrast.ts.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

import { describe, expect, it } from 'vitest';

import { kebab, readToken } from '../../scripts/lib/swift-tokens';
import { AVATAR_PAIRS, avatarPair } from '../../src/lib/avatarPair';

const swift = readToken('AvatarPalette.swift');
const css = readFileSync(fileURLToPath(new URL('../../src/styles/components.css', import.meta.url)), 'utf8');

/** The app's own hash, 64 bits long, as `AvatarPalette.pair` writes it. */
function appIndex(id: string): number {
  let hash = 0xcbf29ce484222325n;
  for (const byte of new TextEncoder().encode(id)) hash = ((hash ^ BigInt(byte)) * 0x100000001b3n) % 2n ** 64n;
  return Number(hash % 8n);
}

describe('avatar pairs', () => {
  it('are the eight of the app, in its order', () => {
    const cases = [...(/enum AvatarPalette[^{]*\{([\s\S]*?)var start/.exec(swift)?.[1] ?? '').matchAll(/case (\w+)/g)].map((match) => kebab(match[1] ?? ''));
    expect(AVATAR_PAIRS).toEqual(cases);
  });

  it.each(['maria', 'studio-ana', 'Ana', 'مريم', 'Zoë', '', '0d2f9c4e-77aa-4f51-9b0f-2c1d3e4f5a6b'])('%j has the color the app gives it', (id) => {
    expect(avatarPair(id)).toBe(AVATAR_PAIRS[appIndex(id)]);
  });

  it('each has its class with its own three tokens, and no older pair is left', () => {
    for (const pair of AVATAR_PAIRS) {
      expect(css).toMatch(new RegExp(`\\.avatar-${pair} \\{ --avatar-start: var\\(--avatar-${pair}-start\\); --avatar-end: var\\(--avatar-${pair}-end\\); --avatar-text: var\\(--avatar-${pair}-text\\); \\}`));
    }
    expect(css).not.toMatch(/\.avatar-(rose|sage|sand|peach)\b/);
  });

  it('the gradient follows the reading direction', () => {
    expect(css).toMatch(/\.avatar \{[^}]*linear-gradient\(135deg/);
    expect(css).toMatch(/\[dir='rtl'\] \.avatar \{ background: linear-gradient\(225deg/);
  });
});
