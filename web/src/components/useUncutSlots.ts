// When a time is chosen the action bar sticks over the end of the list. A row of times left half under it has targets
// a few pixels tall and times nobody can read (WCAG 2.5.8), so the page moves by that row, never more. The scroll is
// instant, so Reduce Motion needs nothing.

import { useLayoutEffect, useRef, type MutableRef } from 'preact/hooks';

/** How far to scroll so that no row is cut by `edge` (the top of the bar); 0 when none is. */
export function cutDistance(rows: readonly { readonly top: number; readonly bottom: number }[], edge: number): number {
  const cut = rows.find((row) => row.top < edge && row.bottom > edge);
  return cut === undefined ? 0 : Math.ceil(cut.bottom - edge);
}

export function useUncutSlots(selected: string | null): MutableRef<HTMLDivElement | null> {
  const list = useRef<HTMLDivElement | null>(null);
  useLayoutEffect(() => {
    const bar = document.querySelector('.bar');
    if (selected === null || list.current === null || bar === null) return;
    const rows = [...list.current.querySelectorAll('button')].map((button) => button.getBoundingClientRect());
    const distance = cutDistance(rows, bar.getBoundingClientRect().top);
    if (distance > 0) window.scrollBy(0, distance);
  }, [selected]);
  return list;
}
