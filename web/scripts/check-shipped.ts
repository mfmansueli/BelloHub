// SEC-34: the production build carries nothing dev-only (scripts/lib/shipped.ts says what). Run after `vite build`
// (npm run build does, next to the size budget). Exits 1 on any problem.

import { readdirSync, readFileSync, statSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { hostingProblems, shippedProblems, type ShippedFile } from './lib/shipped';

const web = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const dist = join(web, 'dist');

function walk(directory: string): string[] {
  return readdirSync(directory).flatMap((entry) => {
    const path = join(directory, entry);
    return statSync(path).isDirectory() ? walk(path) : [path];
  });
}

const files: ShippedFile[] = walk(dist).map((path) => ({
  path: relative(dist, path).split('\\').join('/'),
  text: /\.(js|css|html)$/.test(path) ? readFileSync(path, 'utf8') : null,
}));
const firebase = JSON.parse(readFileSync(join(web, '../firebase/firebase.json'), 'utf8')) as { hosting?: { public?: unknown } };
const problems = [...shippedProblems(files), ...hostingProblems(firebase.hosting?.public)];

if (problems.length > 0) {
  for (const problem of problems) process.stderr.write(`FAIL shipped: ${problem}\n`);
  process.exit(1);
}
process.stdout.write(`shipped files: ok (${files.length} files, nothing dev-only)\n`);
