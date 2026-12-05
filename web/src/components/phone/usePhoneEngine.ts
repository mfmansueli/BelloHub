// The engine with the data of one calling code, for a phone field on the screen. Until it is here the field is a plain
// text field; a load that failed is tried again when she comes back to the field and when the form is sent.

import { useCallback, useEffect, useRef, useState } from 'preact/hooks';

import type { PhoneEngine } from '../../../phone-engine/src/engine';
import { phones } from '../../lib/phone/phones';

interface PhoneEngineState {
  /** Null until it is loaded, or when it could not be. */
  readonly engine: PhoneEngine | null;
  /** Loads what is missing for `code`, then calls `onReady` on the component's current render. */
  readonly need: (code: string | null) => void;
  /** Forgets the failed loads, so the next `need` tries again. */
  readonly retry: () => void;
}

export function usePhoneEngine(code: string | null, onReady: () => void): PhoneEngineState {
  const [engine, setEngine] = useState<PhoneEngine | null>(phones.current());
  const ready = useRef(onReady);
  ready.current = onReady;
  const failed = useRef(new Set<string | null>());
  const alive = useRef(true);

  const need = useCallback((wanted: string | null): void => {
    if (failed.current.has(wanted)) return;
    void phones.load(wanted).then((loaded) => {
      if (!alive.current) return;
      if (loaded === null) {
        // Not on every key: a dead connection would be asked again and again.
        failed.current.add(wanted);
        return;
      }
      setEngine(loaded);
      ready.current();
    });
  }, []);

  const retry = useCallback((): void => {
    if (failed.current.size === 0) return;
    const missing = [...failed.current];
    failed.current.clear();
    for (const wanted of missing) need(wanted);
  }, [need]);

  useEffect(() => {
    alive.current = true;
    return () => {
      alive.current = false;
    };
  }, []);
  useEffect(() => {
    need(code);
  }, [need, code]);

  return { engine, need, retry };
}
