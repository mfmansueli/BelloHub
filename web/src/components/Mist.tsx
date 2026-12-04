// The drifting mist (D164): four soft clouds behind the first page and the pages that end something, the plain page
// always in view. Only CSS moves it (components.css), for 60 seconds, and never with Reduce Motion. Its colors, paths and
// speed are the app's (scripts/lib/mist.ts). A decoration: hidden from screen readers and from the pointer.

import type { JSX } from 'preact';

export function Mist(): JSX.Element {
  return (
    <div class="mist" aria-hidden="true" data-testid="mist">
      <i />
      <i />
      <i />
      <i />
    </div>
  );
}
