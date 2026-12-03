// A problem that appears at the end of a long page, behind the bottom bar, is not seen by the person who tapped Send
// (board 4F): when it appears, the page scrolls it into view. The scroll is instant, so Reduce Motion needs nothing.

import { useLayoutEffect, useRef, type MutableRef } from 'preact/hooks';

export function useBringIntoView(problem: unknown): MutableRef<HTMLDivElement | null> {
  const ref = useRef<HTMLDivElement | null>(null);
  useLayoutEffect(() => {
    if (problem !== null && problem !== false) ref.current?.scrollIntoView({ block: 'center' });
  }, [problem]);
  return ref;
}
