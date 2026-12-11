// SEC-34: the production build never carries dev-only code (scripts/lib/shipped.ts, run by scripts/check-shipped.ts).

import { describe, expect, it } from 'vitest';

import { hostingProblems, shippedProblems } from '../../scripts/lib/shipped';

describe('shippedProblems', () => {
  it('passes a clean build: hashed chunks, fonts, phone data, the page', () => {
    expect(
      shippedProblems([
        { path: 'index.html', text: '<script type="module" src="/assets/index-a1.js"></script>' },
        { path: 'assets/index-a1.js', text: 'fetch("/api/getFormLinkContext")' },
        { path: 'assets/index-b2.css', text: 'body{margin:0}' },
        { path: 'fonts/inter.woff2', text: null },
        { path: 'phone/BR.json', text: null },
      ]),
    ).toEqual([]);
  });

  it('refuses source maps, environment and source files', () => {
    expect(
      shippedProblems([
        { path: 'assets/index-a1.js.map', text: null },
        { path: '.env.e2e', text: null },
        { path: 'assets/main.tsx', text: null },
      ]),
    ).toEqual(['assets/index-a1.js.map: a source map', '.env.e2e: an environment file', 'assets/main.tsx: a source file']);
  });

  it.each([
    ['//# sourceMappingURL=index-a1.js.map', 'a source map reference'],
    ['fetch("/__test/seed-form-link")', 'test controls'],
    ['import "../test/mock-server/api"', 'the mock server'],
    ['const api = "http://127.0.0.1:4010/api"', 'a local address'],
    ['new URL("http://localhost:5173")', 'a local address'],
    ['import "/@vite/client"', 'hot reload'],
  ])('refuses %s', (text, why) => {
    expect(shippedProblems([{ path: 'assets/x.js', text }]).join('\n')).toContain(why);
  });
});

describe('hostingProblems', () => {
  it('Hosting serves the production build and nothing else', () => {
    expect(hostingProblems('../web/dist')).toEqual([]);
    expect(hostingProblems('../web/dist-e2e')).toHaveLength(1);
    expect(hostingProblems(undefined)).toHaveLength(1);
  });
});
