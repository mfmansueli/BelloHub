// D232 (W8d): whether the browser says it is online. A form keeps what she wrote in the page's memory whatever the
// network does (nothing is stored, docs/06), so losing the connection only matters at "Send"; the page says so as soon
// as it happens, and says when it is back.

import { useEffect, useState } from 'preact/hooks';

export function useOnline(): boolean {
  const [online, setOnline] = useState(() => typeof navigator === 'undefined' || navigator.onLine);
  useEffect(() => {
    const up = (): void => {
      setOnline(true);
    };
    const down = (): void => {
      setOnline(false);
    };
    window.addEventListener('online', up);
    window.addEventListener('offline', down);
    return () => {
      window.removeEventListener('online', up);
      window.removeEventListener('offline', down);
    };
  }, []);
  return online;
}
