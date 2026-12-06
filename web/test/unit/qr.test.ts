// The consent page's QR code (lib/qr.ts), read back the way a phone camera reads it: the format bits name level M and
// a mask, the mask comes off, the codewords are taken in the zigzag order, every block's Reed-Solomon syndromes are
// zero (computed here by evaluating the polynomial, not by the encoder's division), and the byte segment is the text.

import { describe, expect, it } from 'vitest';

import { MAX_QR_BYTES, qrModules, qrPath } from '../../src/lib/qr';

const BLOCKS: Readonly<Record<number, readonly [number, readonly (readonly [number, number])[]]>> = {
  1: [10, [[1, 16]]],
  2: [16, [[1, 28]]],
  3: [26, [[1, 44]]],
  4: [18, [[2, 32]]],
  5: [24, [[2, 43]]],
  6: [16, [[4, 27]]],
  7: [18, [[4, 31]]],
  8: [22, [[2, 38], [2, 39]]],
  9: [22, [[3, 36], [2, 37]]],
  10: [26, [[4, 43], [1, 44]]],
};

const ALIGNMENT: Readonly<Record<number, readonly number[]>> = {
  2: [6, 18], 3: [6, 22], 4: [6, 26], 5: [6, 30], 6: [6, 34], 7: [6, 22, 38], 8: [6, 24, 42], 9: [6, 26, 46], 10: [6, 28, 50],
};

function gfMultiply(a: number, b: number): number {
  let result = 0;
  let x = a;
  let y = b;
  while (y > 0) {
    if ((y & 1) === 1) result ^= x;
    x = x & 0x80 ? ((x << 1) ^ 0x11d) & 0xff : x << 1;
    y >>>= 1;
  }
  return result;
}

/** The text a reader gets out of the modules, or a description of what is wrong. */
function read(modules: boolean[][]): string {
  const size = modules.length;
  const version = (size - 17) / 4;
  const at = (x: number, y: number): boolean => modules[y]?.[x] === true;
  // Format bits, first copy, MSB first as placed (bits 14..0).
  let format = 0;
  const firstCopy: [number, number][] = [];
  for (let i = 0; i <= 5; i += 1) firstCopy.push([8, i]);
  firstCopy.push([8, 7], [8, 8], [7, 8]);
  for (let i = 9; i < 15; i += 1) firstCopy.push([14 - i, 8]);
  firstCopy.forEach(([x, y], i) => {
    if (at(x, y)) format |= 1 << i;
  });
  const data = format ^ 0x5412;
  const level = data >>> 13;
  const mask = (data >>> 10) & 7;
  if (level !== 0) return `level ${String(level)}`;
  // Function modules, as the standard draws them.
  const fixed = Array.from({ length: size }, () => new Array<boolean>(size).fill(false));
  const mark = (x: number, y: number): void => {
    const line = fixed[y];
    if (line !== undefined && x >= 0 && x < size) line[x] = true;
  };
  for (let i = 0; i < size; i += 1) {
    mark(6, i);
    mark(i, 6);
  }
  for (let y = 0; y < 9; y += 1) for (let x = 0; x < 9; x += 1) mark(x, y);
  for (let y = 0; y < 9; y += 1) for (let x = size - 8; x < size; x += 1) mark(x, y);
  for (let y = size - 8; y < size; y += 1) for (let x = 0; x < 9; x += 1) mark(x, y);
  const centres = ALIGNMENT[version] ?? [];
  const last = centres[centres.length - 1];
  for (const cy of centres) {
    for (const cx of centres) {
      if ((cx === 6 && cy === 6) || (cx === 6 && cy === last) || (cx === last && cy === 6)) continue;
      for (let dy = -2; dy <= 2; dy += 1) for (let dx = -2; dx <= 2; dx += 1) mark(cx + dx, cy + dy);
    }
  }
  if (version >= 7) {
    for (let a = size - 11; a < size - 8; a += 1) {
      for (let b = 0; b < 6; b += 1) {
        mark(a, b);
        mark(b, a);
      }
    }
  }
  const masks = [
    (r: number, c: number) => (r + c) % 2 === 0,
    (r: number) => r % 2 === 0,
    (_r: number, c: number) => c % 3 === 0,
    (r: number, c: number) => (r + c) % 3 === 0,
    (r: number, c: number) => (Math.floor(r / 2) + Math.floor(c / 3)) % 2 === 0,
    (r: number, c: number) => ((r * c) % 2) + ((r * c) % 3) === 0,
    (r: number, c: number) => (((r * c) % 2) + ((r * c) % 3)) % 2 === 0,
    (r: number, c: number) => (((r + c) % 2) + ((r * c) % 3)) % 2 === 0,
  ];
  const rule = masks[mask];
  if (rule === undefined) return 'mask';
  const bits: number[] = [];
  for (let right = size - 1; right >= 1; right -= 2) {
    if (right === 6) right = 5;
    for (let vertical = 0; vertical < size; vertical += 1) {
      for (let j = 0; j < 2; j += 1) {
        const x = right - j;
        const y = ((right + 1) & 2) === 0 ? size - 1 - vertical : vertical;
        if (fixed[y]?.[x] === true) continue;
        bits.push(at(x, y) !== rule(y, x) ? 1 : 0);
      }
    }
  }
  const words: number[] = [];
  for (let i = 0; i + 8 <= bits.length; i += 8) words.push(bits.slice(i, i + 8).reduce((byte, bit) => (byte << 1) | bit, 0));
  const [ec, groups] = BLOCKS[version] ?? [0, []];
  const sizes = groups.flatMap(([count, length]) => new Array<number>(count).fill(length));
  const blocks = sizes.map(() => [] as number[]);
  let index = 0;
  for (let i = 0; i < Math.max(...sizes); i += 1) {
    sizes.forEach((length, block) => {
      if (i < length) blocks[block]?.push(words[index++] ?? 0);
    });
  }
  const dataWords = blocks.flatMap((block) => [...block]);
  for (let i = 0; i < ec; i += 1) blocks.forEach((block) => block.push(words[index++] ?? 0));
  // Every syndrome S_i = C(alpha^i) is zero for a valid block.
  let alpha = 1;
  for (let i = 0; i < ec; i += 1) {
    for (const block of blocks) {
      const syndrome = block.reduce((sum, word) => gfMultiply(sum, alpha) ^ word, 0);
      if (syndrome !== 0) return 'syndrome';
    }
    alpha = gfMultiply(alpha, 2);
  }
  const stream = dataWords.flatMap((word) => Array.from({ length: 8 }, (_, bit) => (word >>> (7 - bit)) & 1));
  const take = (length: number): number => stream.splice(0, length).reduce((value, bit) => value * 2 + bit, 0);
  if (take(4) !== 0b0100) return 'mode';
  const length = take(version < 10 ? 8 : 16);
  return new TextDecoder().decode(Uint8Array.from({ length }, () => take(8)));
}

describe('the QR code that opens the page on a phone', () => {
  it('reads back as the page address, from version 1 to 10', () => {
    const texts = ['x', 'https://bellohub.app/f/AbCdEfGhIjKlMnOpQrStUv', 'https://bellohub.app/f/' + 'a'.repeat(30)];
    // Versions 5 to 10, the ones with several blocks and (from 7) the version bits.
    for (const length of [70, 90, 110, 140, 170, MAX_QR_BYTES]) texts.push('h'.repeat(length));
    for (const text of texts) expect(read(qrModules(text))).toBe(text);
  });

  it('reads back any letters as UTF-8', () => {
    expect(read(qrModules('https://bellohub.app/f/مرحبا'))).toBe('https://bellohub.app/f/مرحبا');
  });

  it('grows with the text: 21 modules for a short one, 57 for the longest', () => {
    expect(qrModules('x')).toHaveLength(21);
    expect(qrModules('h'.repeat(MAX_QR_BYTES))).toHaveLength(57);
  });

  it('refuses a text longer than the largest version', () => {
    expect(() => qrModules('h'.repeat(MAX_QR_BYTES + 1))).toThrow(RangeError);
  });

  it('draws one square per dark module, inside the quiet zone', () => {
    expect(qrPath([[true, false], [false, true]], 4)).toBe('M4 4h1v1h-1zM5 5h1v1h-1z');
  });
});
