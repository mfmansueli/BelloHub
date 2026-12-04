// Requests wait while the page is being left. From the moment she leaves until the next page arrives, WebKit (Safari and
// the in-app browsers) refuses every request the page starts and reports it as an uncaught error ("due to access control
// checks"); on a slow link the page also showed "could not load" for that moment. A request that waits is never sent:
// it goes away with the page. No event says that a leave was called off (a stopped load, a file, a phone link), so the
// wait ends by itself, and a page that comes back from the browser's history cache asks at once.

/** Long enough for the next page to arrive, short enough for a page that stays after all. */
export const LEAVE_WAIT_MS = 3_000;

/** Null when nothing is being left: the request goes out in the same task. */
export type PageLeave = () => Promise<void> | null;

export function createPageLeave(page: EventTarget | undefined, waitMs = LEAVE_WAIT_MS): PageLeave {
  let until: number | null = null;
  page?.addEventListener('beforeunload', () => {
    until = Date.now() + waitMs;
  });
  page?.addEventListener('pageshow', () => {
    until = null;
  });
  const left = (): number => (until === null ? 0 : until - Date.now());
  const wait = async (): Promise<void> => {
    // A second try to leave during the wait starts it again.
    for (let ms = left(); ms > 0; ms = left()) await new Promise((resolve) => setTimeout(resolve, ms));
  };
  return () => (left() > 0 ? wait() : null);
}

/** The one watch of this page, shared by everything that asks the server for something. */
export const pageLeave: PageLeave = createPageLeave(typeof window === 'undefined' ? undefined : window);
