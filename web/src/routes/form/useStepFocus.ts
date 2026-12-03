// Each step is a new screen to a screen reader: from the second one on, focus goes to its heading.

import { useLayoutEffect, useRef } from 'preact/hooks';

export function useStepFocus(key: string): void {
  const first = useRef(true);
  useLayoutEffect(() => {
    if (first.current) {
      first.current = false;
      return;
    }
    window.scrollTo(0, 0);
    document.getElementById('page-title')?.focus({ preventScroll: true });
  }, [key]);
}
