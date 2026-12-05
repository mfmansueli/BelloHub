// The telephone engine on the page (decision K): its chunk and one small data file per calling code, loaded when a phone
// field needs them. A failed load is not kept, so the next try starts again. Nothing typed ever leaves the page.

import type { ParseResult, PhoneEngine, PhoneIndex, Purpose, SameResult } from '../../../phone-engine/src/engine';
import { callingCodeOfCountry } from './countries';
import { isCodeData } from './phoneData';

export interface PhoneLoaderDeps {
  readonly importEngine: () => Promise<{ readonly createEngine: (index: PhoneIndex) => PhoneEngine }>;
  readonly fetchData: (code: string, again: boolean) => Promise<unknown>;
  readonly index: PhoneIndex;
  readonly timeoutMs: number;
}

export interface PhoneLoader {
  /** The engine when it is already here. Its data may still be missing. */
  readonly current: () => PhoneEngine | null;
  /** The engine with the data of `code`; null when one of them could not load. */
  readonly load: (code: string | null) => Promise<PhoneEngine | null>;
  /** Reads a number, loading what that takes. Never `needsData`: without its data the answer is `engineUnavailable`. */
  readonly parse: (text: string, country: string | null, purpose: Purpose) => Promise<ParseResult>;
  /** Null when the engine or the data could not load. */
  readonly same: (
    aText: string,
    aCountry: string | null,
    bText: string,
    bCountry: string | null,
    purpose: Purpose,
  ) => Promise<Exclude<SameResult, 'needsData'> | null>;
}

const UNAVAILABLE: ParseResult = { ok: false, reason: 'engineUnavailable' };
/** The country's own code, the code of a text with a plus, and the second reading of a 00 text. */
const MAX_TURNS = 4;

function within<T>(promise: Promise<T>, ms: number): Promise<T> {
  return new Promise((resolve, reject) => {
    const timer = setTimeout(() => {
      reject(new Error('timeout'));
    }, ms);
    promise.then(resolve, reject).finally(() => {
      clearTimeout(timer);
    });
  });
}

export function createPhoneLoader(deps: PhoneLoaderDeps): PhoneLoader {
  let engine: PhoneEngine | null = null;
  let loadingEngine: Promise<PhoneEngine | null> | null = null;
  const loadingCodes = new Map<string, Promise<unknown>>();
  const failedCodes = new Set<string>();

  const loadEngine = (): Promise<PhoneEngine | null> => {
    if (engine !== null) return Promise.resolve(engine);
    loadingEngine ??= within(deps.importEngine(), deps.timeoutMs)
      .then(
        ({ createEngine }) => {
          engine ??= createEngine(deps.index);
          return engine;
        },
        () => null,
      )
      .finally(() => {
        loadingEngine = null;
      });
    return loadingEngine;
  };

  /** The file of a code, checked; null when it could not load. */
  const loadData = (code: string): Promise<unknown> => {
    let loading = loadingCodes.get(code);
    if (loading === undefined) {
      loading = within(deps.fetchData(code, failedCodes.has(code)), deps.timeoutMs)
        .then(
          (data) => (isCodeData(data, code) ? data : null),
          () => null,
        )
        .then((data) => {
          if (data === null) failedCodes.add(code);
          else failedCodes.delete(code);
          return data;
        })
        .finally(() => {
          loadingCodes.delete(code);
        });
      loadingCodes.set(code, loading);
    }
    return loading;
  };

  const load = async (code: string | null): Promise<PhoneEngine | null> => {
    if (code === null || engine?.hasData(code) === true) return loadEngine();
    const [ready, data] = await Promise.all([loadEngine(), loadData(code)]);
    if (ready === null) return null;
    if (isCodeData(data, code)) ready.addData(code, data);
    return ready.hasData(code) ? ready : null;
  };

  const parse = async (text: string, country: string | null, purpose: Purpose): Promise<ParseResult> => {
    let ready = await load(callingCodeOfCountry(country));
    for (let turn = 0; turn < MAX_TURNS && ready !== null; turn += 1) {
      const answer = ready.parse(text, country, purpose);
      if (answer.ok || answer.reason !== 'needsData') return answer;
      if (answer.callingCode === undefined) break;
      ready = await load(answer.callingCode);
    }
    return UNAVAILABLE;
  };

  return {
    current: () => engine,
    load,
    parse,
    async same(aText, aCountry, bText, bCountry, purpose) {
      // Reading both loads what comparing them needs.
      await Promise.all([parse(aText, aCountry, purpose), parse(bText, bCountry, purpose)]);
      const answer = engine?.same(aText, aCountry, bText, bCountry, purpose) ?? 'needsData';
      return answer === 'needsData' ? null : answer;
    },
  };
}
