// A QR code (ISO/IEC 18004) for one short text, made in the page: byte mode, error correction level M, versions 1 to
// 10 (up to 213 bytes, far more than a form link). The consent page draws it on a computer so the person can open the
// same page on a phone, where the finger signature and the front camera work (D191). Written here instead of pulling a
// library: the page loads nothing from elsewhere, and this is about two hundred lines that the unit tests read back
// with a real decoder (test/unit/qr.test.ts).

/** Per version (index 0 is version 1): error correction codewords per block, then [blocks, data codewords] groups (level M). */
const BLOCKS_M: readonly (readonly [number, readonly (readonly [number, number])[]])[] = [
  [10, [[1, 16]]],
  [16, [[1, 28]]],
  [26, [[1, 44]]],
  [18, [[2, 32]]],
  [24, [[2, 43]]],
  [16, [[4, 27]]],
  [18, [[4, 31]]],
  [22, [[2, 38], [2, 39]]],
  [22, [[3, 36], [2, 37]]],
  [26, [[4, 43], [1, 44]]],
];

/** Centres of the alignment patterns per version (index 0 is version 1). */
const ALIGNMENT: readonly (readonly number[])[] = [[], [6, 18], [6, 22], [6, 26], [6, 30], [6, 34], [6, 22, 38], [6, 24, 42], [6, 26, 46], [6, 28, 50]];

/** Level M's two format bits (L = 1, M = 0, Q = 3, H = 2). */
const LEVEL_M_BITS = 0;

export const MAX_QR_BYTES = 213;

// MARK: - Reed-Solomon over GF(256), polynomial 0x11D

function multiply(a: number, b: number): number {
  let result = 0;
  for (let bit = 7; bit >= 0; bit -= 1) {
    result = (result << 1) ^ ((result >>> 7) * 0x11d);
    result ^= ((b >>> bit) & 1) * a;
  }
  return result & 0xff;
}

function generator(degree: number): number[] {
  const result = new Array<number>(degree).fill(0);
  result[degree - 1] = 1;
  let root = 1;
  for (let i = 0; i < degree; i += 1) {
    for (let j = 0; j < degree; j += 1) {
      result[j] = multiply(result[j] ?? 0, root) ^ (result[j + 1] ?? 0);
    }
    root = multiply(root, 0x02);
  }
  return result;
}

function remainder(data: readonly number[], divisor: readonly number[]): number[] {
  const result = new Array<number>(divisor.length).fill(0);
  for (const byte of data) {
    const factor = byte ^ (result.shift() ?? 0);
    result.push(0);
    divisor.forEach((coefficient, index) => {
      result[index] = (result[index] ?? 0) ^ multiply(coefficient, factor);
    });
  }
  return result;
}

// MARK: - Codewords

function dataCapacity(version: number): number {
  const [, groups] = BLOCKS_M[version - 1] ?? [0, []];
  return groups.reduce((sum, [blocks, words]) => sum + blocks * words, 0);
}

function versionFor(length: number): number {
  for (let version = 1; version <= BLOCKS_M.length; version += 1) {
    const countBits = version < 10 ? 8 : 16;
    if (4 + countBits + length * 8 <= dataCapacity(version) * 8) return version;
  }
  throw new RangeError('text too long for a QR code');
}

function codewords(bytes: Uint8Array, version: number): number[] {
  const capacity = dataCapacity(version);
  const bits: number[] = [];
  const push = (value: number, length: number): void => {
    for (let bit = length - 1; bit >= 0; bit -= 1) bits.push((value >>> bit) & 1);
  };
  push(0b0100, 4);
  push(bytes.length, version < 10 ? 8 : 16);
  for (const byte of bytes) push(byte, 8);
  push(0, Math.min(4, capacity * 8 - bits.length));
  push(0, (8 - (bits.length % 8)) % 8);
  const data: number[] = [];
  for (let at = 0; at < bits.length; at += 8) data.push(bits.slice(at, at + 8).reduce((byte, bit) => (byte << 1) | bit, 0));
  for (let pad = 0xec; data.length < capacity; pad ^= 0xec ^ 0x11) data.push(pad);

  const [ecPerBlock, groups] = BLOCKS_M[version - 1] ?? [0, []];
  const divisor = generator(ecPerBlock);
  const blocks: { data: number[]; ec: number[] }[] = [];
  let offset = 0;
  for (const [count, words] of groups) {
    for (let block = 0; block < count; block += 1) {
      const part = data.slice(offset, offset + words);
      offset += words;
      blocks.push({ data: part, ec: remainder(part, divisor) });
    }
  }
  const longest = Math.max(...blocks.map((block) => block.data.length));
  const result: number[] = [];
  for (let index = 0; index < longest; index += 1) {
    for (const block of blocks) if (index < block.data.length) result.push(block.data[index] ?? 0);
  }
  for (let index = 0; index < ecPerBlock; index += 1) for (const block of blocks) result.push(block.ec[index] ?? 0);
  return result;
}

// MARK: - The matrix

const MASKS: readonly ((row: number, column: number) => boolean)[] = [
  (r, c) => (r + c) % 2 === 0,
  (r) => r % 2 === 0,
  (_r, c) => c % 3 === 0,
  (r, c) => (r + c) % 3 === 0,
  (r, c) => (Math.floor(r / 2) + Math.floor(c / 3)) % 2 === 0,
  (r, c) => ((r * c) % 2) + ((r * c) % 3) === 0,
  (r, c) => (((r * c) % 2) + ((r * c) % 3)) % 2 === 0,
  (r, c) => (((r + c) % 2) + ((r * c) % 3)) % 2 === 0,
];

class Matrix {
  readonly size: number;
  readonly dark: boolean[][];
  readonly fixed: boolean[][];

  constructor(readonly version: number) {
    this.size = version * 4 + 17;
    this.dark = Array.from({ length: this.size }, () => new Array<boolean>(this.size).fill(false));
    this.fixed = Array.from({ length: this.size }, () => new Array<boolean>(this.size).fill(false));
  }

  set(column: number, row: number, dark: boolean): void {
    const line = this.dark[row];
    const fixedLine = this.fixed[row];
    if (line === undefined || fixedLine === undefined) return;
    line[column] = dark;
    fixedLine[column] = true;
  }

  patterns(): void {
    const size = this.size;
    for (let i = 0; i < size; i += 1) {
      this.set(6, i, i % 2 === 0);
      this.set(i, 6, i % 2 === 0);
    }
    for (const [cx, cy] of [[3, 3], [size - 4, 3], [3, size - 4]] as const) {
      for (let dy = -4; dy <= 4; dy += 1) {
        for (let dx = -4; dx <= 4; dx += 1) {
          const x = cx + dx;
          const y = cy + dy;
          if (x < 0 || y < 0 || x >= size || y >= size) continue;
          const distance = Math.max(Math.abs(dx), Math.abs(dy));
          this.set(x, y, distance !== 2 && distance !== 4);
        }
      }
    }
    const centres = ALIGNMENT[this.version - 1] ?? [];
    const last = centres.length - 1;
    centres.forEach((cy, i) => {
      centres.forEach((cx, j) => {
        // The three corners that hold a finder pattern get none.
        if ((i === 0 && j === 0) || (i === 0 && j === last) || (i === last && j === 0)) return;
        for (let dy = -2; dy <= 2; dy += 1) for (let dx = -2; dx <= 2; dx += 1) this.set(cx + dx, cy + dy, Math.max(Math.abs(dx), Math.abs(dy)) !== 1);
      });
    });
    this.format(0);
    if (this.version >= 7) {
      let rem = this.version;
      for (let i = 0; i < 12; i += 1) rem = (rem << 1) ^ ((rem >>> 11) * 0x1f25);
      const bits = (this.version << 12) | rem;
      for (let i = 0; i < 18; i += 1) {
        const bit = ((bits >>> i) & 1) === 1;
        const a = size - 11 + (i % 3);
        const b = Math.floor(i / 3);
        this.set(a, b, bit);
        this.set(b, a, bit);
      }
    }
  }

  format(mask: number): void {
    const data = (LEVEL_M_BITS << 3) | mask;
    let rem = data;
    for (let i = 0; i < 10; i += 1) rem = (rem << 1) ^ ((rem >>> 9) * 0x537);
    const bits = ((data << 10) | rem) ^ 0x5412;
    const bit = (i: number): boolean => ((bits >>> i) & 1) === 1;
    const size = this.size;
    for (let i = 0; i <= 5; i += 1) this.set(8, i, bit(i));
    this.set(8, 7, bit(6));
    this.set(8, 8, bit(7));
    this.set(7, 8, bit(8));
    for (let i = 9; i < 15; i += 1) this.set(14 - i, 8, bit(i));
    for (let i = 0; i < 8; i += 1) this.set(size - 1 - i, 8, bit(i));
    for (let i = 8; i < 15; i += 1) this.set(8, size - 15 + i, bit(i));
    this.set(8, size - 8, true);
  }

  place(words: readonly number[]): void {
    const size = this.size;
    let index = 0;
    for (let right = size - 1; right >= 1; right -= 2) {
      if (right === 6) right = 5;
      for (let vertical = 0; vertical < size; vertical += 1) {
        for (let j = 0; j < 2; j += 1) {
          const x = right - j;
          const upward = ((right + 1) & 2) === 0;
          const y = upward ? size - 1 - vertical : vertical;
          if (this.fixed[y]?.[x] === true || index >= words.length * 8) continue;
          const line = this.dark[y];
          if (line !== undefined) line[x] = (((words[index >>> 3] ?? 0) >>> (7 - (index & 7))) & 1) === 1;
          index += 1;
        }
      }
    }
  }

  applyMask(mask: number): void {
    const rule = MASKS[mask] ?? MASKS[0];
    for (let y = 0; y < this.size; y += 1) {
      for (let x = 0; x < this.size; x += 1) {
        const line = this.dark[y];
        if (line !== undefined && this.fixed[y]?.[x] !== true && rule?.(y, x) === true) line[x] = !line[x];
      }
    }
  }

  /** The usual penalty (runs, 2 by 2 blocks, finder look-alikes, balance): the mask with the lowest reads best. */
  penalty(): number {
    const size = this.size;
    const at = (x: number, y: number): boolean => this.dark[y]?.[x] === true;
    let score = 0;
    for (const horizontal of [true, false]) {
      for (let a = 0; a < size; a += 1) {
        let run = 1;
        let line = '';
        for (let b = 0; b < size; b += 1) {
          const value = horizontal ? at(b, a) : at(a, b);
          line += value ? '1' : '0';
          if (b > 0 && value === (horizontal ? at(b - 1, a) : at(a, b - 1))) {
            run += 1;
            if (run === 5) score += 3;
            else if (run > 5) score += 1;
          } else run = 1;
        }
        score += 40 * ((line.match(/(?=10111010000|00001011101)/g) ?? []).length);
      }
    }
    for (let y = 0; y + 1 < size; y += 1) {
      for (let x = 0; x + 1 < size; x += 1) {
        const value = at(x, y);
        if (value === at(x + 1, y) && value === at(x, y + 1) && value === at(x + 1, y + 1)) score += 3;
      }
    }
    const dark = this.dark.reduce((sum, line) => sum + line.filter(Boolean).length, 0);
    const total = size * size;
    score += 10 * Math.max(0, Math.ceil(Math.abs(dark * 20 - total * 10) / total) - 1);
    return score;
  }
}

/** The modules of the QR code for `text` (true is dark), row by row, without the quiet zone. */
export function qrModules(text: string): boolean[][] {
  const bytes = new TextEncoder().encode(text);
  const version = versionFor(bytes.length);
  const words = codewords(bytes, version);
  let best: { matrix: Matrix; score: number } | null = null;
  for (let mask = 0; mask < MASKS.length; mask += 1) {
    const matrix = new Matrix(version);
    matrix.patterns();
    matrix.place(words);
    matrix.applyMask(mask);
    matrix.format(mask);
    const score = matrix.penalty();
    if (best === null || score < best.score) best = { matrix, score };
  }
  return best?.matrix.dark ?? [];
}

/** One SVG path for the dark modules, one unit per module, offset by the quiet zone. */
export function qrPath(modules: readonly (readonly boolean[])[], quiet = 4): string {
  const parts: string[] = [];
  modules.forEach((line, y) => {
    line.forEach((dark, x) => {
      if (dark) parts.push(`M${String(x + quiet)} ${String(y + quiet)}h1v1h-1z`);
    });
  });
  return parts.join('');
}
