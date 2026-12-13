// SEC-34: what the production build (dist/, the only folder Hosting serves) must never carry. The page has no debug
// flag and no test hook in src/; the mock server, its /__test/ controls, the e2e builds (dist-e2e*, own folders) and the
// dev server stay out of what ships. This is the check that keeps it so, on every `npm run build`. Pure: the script
// (scripts/check-shipped.ts) reads the files, the unit test feeds it fakes.

export interface ShippedFile {
  /** Relative to dist/, with forward slashes. */
  readonly path: string;
  /** The text of a .js, .css or .html file; null for anything else (fonts, images, phone data). */
  readonly text: string | null;
}

/** Strings that only the dev server, the mock API or the test controls use. */
const MARKERS: readonly { readonly pattern: RegExp; readonly why: string }[] = [
  { pattern: /sourceMappingURL=/, why: 'a source map reference (sourcemap must stay false)' },
  { pattern: /\/__test\//, why: 'the mock server\'s test controls' },
  { pattern: /mock-server/, why: 'the mock server' },
  { pattern: /127\.0\.0\.1|localhost:\d/, why: 'a local address (the dev or mock server)' },
  { pattern: /:4010\b|:5173\b/, why: 'the mock or dev server port' },
  { pattern: /\/@vite\/client|import\.meta\.hot/, why: 'the dev server\'s hot reload' },
];

/** Every reason a built file must not ship, one line each; empty when the build is clean. */
export function shippedProblems(files: readonly ShippedFile[]): string[] {
  const problems: string[] = [];
  for (const file of files) {
    if (/\.map$/.test(file.path)) problems.push(`${file.path}: a source map`);
    if (/(^|\/)\.env/.test(file.path)) problems.push(`${file.path}: an environment file`);
    if (/\.(ts|tsx)$/.test(file.path)) problems.push(`${file.path}: a source file`);
    if (file.text === null) continue;
    for (const marker of MARKERS) {
      if (marker.pattern.test(file.text)) problems.push(`${file.path}: ${marker.why}`);
    }
  }
  return problems;
}

/** Hosting must serve the production build, never an e2e build (firebase/firebase.json `hosting.public`). */
export function hostingProblems(hostingPublic: unknown): string[] {
  return hostingPublic === '../web/dist' ? [] : [`firebase.json hosting.public is ${JSON.stringify(hostingPublic)}, expected "../web/dist"`];
}
