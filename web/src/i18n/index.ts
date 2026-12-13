// The page's language: which of the fourteen localizations is active, its catalog (loaded on demand, one JSON per
// language so the initial bundle holds), and the hooks components use to read it. A part (D236: `home`, the address of
// a home visit) is a small catalog of its own per language, loaded only by the screens that need it, so words most
// visits never show do not weigh on every page's language file (the 15 KB budget, docs/10 section 1).

import { useEffect, useMemo, useState } from 'preact/hooks';

import { createStore, useStore } from '../app/store';
import { STORAGE_KEYS, readLocal, writeLocal } from '../lib/storage';
import { DEFAULT_LOCALE, chooseLocale, directionOf, type Direction, type LocaleId } from '../lib/locales';
import { intlTag } from '../lib/format';
import { translate, type Catalog, type Params } from './translate';

const loaders = import.meta.glob<{ default: Catalog }>(
  './{pt-BR,pt-PT,es-MX,es-419,es,en,en-GB,it,fr,de,tr,id,hi,ar}.json',
);

const cache = new Map<LocaleId, Catalog>();
const pending = new Map<LocaleId, Promise<Catalog>>();

export function loadCatalog(id: LocaleId): Promise<Catalog> {
  const cached = cache.get(id);
  if (cached !== undefined) return Promise.resolve(cached);
  let promise = pending.get(id);
  if (promise === undefined) {
    const loader = loaders[`./${id}.json`];
    promise =
      loader === undefined
        ? Promise.reject(new Error('no catalog'))
        : loader().then((module) => {
            cache.set(id, module.default);
            return module.default;
          });
    pending.set(id, promise);
  }
  return promise;
}

export type Translate = (key: string, params?: Params) => string;

export function makeTranslate(catalog: Catalog, locale: LocaleId): Translate {
  // The same tag as the Formatter (Western digits in Arabic), so a count in a sentence and a price beside it agree.
  const tag = intlTag(locale);
  const numbers = new Intl.NumberFormat(tag);
  const plural = new Intl.PluralRules(tag);
  const context = {
    isolate: directionOf(locale) === 'rtl',
    pluralCategory: (count: number): Intl.LDMLPluralRule => plural.select(count),
    formatNumber: (value: number): string => numbers.format(value),
  };
  return (key, params) => translate(catalog, key, params, context);
}

const unready: Translate = (key) => key;

export interface LanguageState {
  readonly locale: LocaleId;
  readonly direction: Direction;
  readonly ready: boolean;
  readonly t: Translate;
}

export const languageStore = createStore<LanguageState>({
  locale: DEFAULT_LOCALE,
  direction: 'ltr',
  ready: false,
  t: unready,
});

function applyToDocument(id: LocaleId): void {
  const root = document.documentElement;
  root.lang = id;
  root.dir = directionOf(id);
}

/** The choice made in this visit, kept in memory too: storage can be blocked in an in-app browser. */
let explicitChoice: string | null = null;

/** Loads the catalog first, then switches, so the page never shows keys or half of one language. */
export async function setLanguage(id: LocaleId, persist = false): Promise<void> {
  const catalog = await loadCatalog(id);
  // Persist first: the page recomputes its language from the stored choice when the store changes.
  if (persist) {
    explicitChoice = id;
    writeLocal(STORAGE_KEYS.language, id);
  }
  applyToDocument(id);
  languageStore.set({ locale: id, direction: directionOf(id), ready: true, t: makeTranslate(catalog, id) });
}

export function preferredLanguages(): readonly string[] {
  if (typeof navigator === 'undefined') return [];
  return navigator.languages.length > 0 ? navigator.languages : [navigator.language];
}

export function storedLanguage(): string | null {
  return explicitChoice ?? readLocal(STORAGE_KEYS.language);
}

/** The language before any professional is known: stored choice, then the browser's, then English. */
export function initialLanguage(): LocaleId {
  return chooseLocale({ stored: storedLanguage(), preferred: preferredLanguages(), offered: [], fallback: DEFAULT_LOCALE });
}

/** The language for a professional's page (docs/07 section 7): the languages she offers decide. */
export function languageForPage(offered: readonly LocaleId[], fallback: LocaleId): LocaleId {
  return chooseLocale({ stored: storedLanguage(), preferred: preferredLanguages(), offered, fallback });
}

export function useI18n(): LanguageState {
  return useStore(languageStore);
}

export function useT(): Translate {
  return useStore(languageStore).t;
}

/** The parts of the catalog loaded on demand (src/i18n/parts/<part>/<locale>.json). */
export type CatalogPart = 'home' | 'forms' | 'preview';

const partLoaders = import.meta.glob<{ default: Catalog }>('./parts/*/*.json');
const parts = new Map<string, Catalog>();

export async function loadPart(part: CatalogPart, id: LocaleId): Promise<Catalog> {
  const key = `${part}/${id}`;
  const cached = parts.get(key);
  if (cached !== undefined) return cached;
  const loader = partLoaders[`./parts/${key}.json`];
  if (loader === undefined) throw new Error('no catalog part');
  const catalog = (await loader()).default;
  parts.set(key, catalog);
  return catalog;
}

/**
 * The page's words with a part's on top, once the part has arrived (null until then: the screen shows a placeholder
 * rather than keys). Every key of the part and of the page's catalog reads through the one function.
 */
export function usePart(part: CatalogPart): Translate | null {
  const { locale, ready } = useI18n();
  const [catalog, setCatalog] = useState<Catalog | null>(() => parts.get(`${part}/${locale}`) ?? null);
  const [loadedFor, setLoadedFor] = useState<LocaleId | null>(() => (parts.has(`${part}/${locale}`) ? locale : null));
  useEffect(() => {
    let current = true;
    let timer: ReturnType<typeof setTimeout> | undefined;
    // A chunk that did not arrive (a flaky network) is asked for again, a few times, a little later each time.
    const load = (attempt: number): void => {
      loadPart(part, locale).then(
        (loaded) => {
          if (!current) return;
          setCatalog(loaded);
          setLoadedFor(locale);
        },
        () => {
          if (current && attempt < 3) timer = setTimeout(() => { load(attempt + 1); }, 500 * (attempt + 1));
        },
      );
    };
    load(0);
    return () => {
      current = false;
      if (timer !== undefined) clearTimeout(timer);
    };
  }, [part, locale]);
  return useMemo(() => {
    const main = cache.get(locale);
    if (!ready || catalog === null || loadedFor !== locale || main === undefined) return null;
    return makeTranslate({ ...main, ...catalog }, locale);
  }, [ready, catalog, loadedFor, locale]);
}
