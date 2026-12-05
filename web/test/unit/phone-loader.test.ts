// Loading the telephone engine and the data of a calling code (decision K): on demand, once, and again after a failure.

import { describe, expect, it, vi } from 'vitest';

import { codeData, index } from '../../phone-engine/test/load';
import { createEngine } from '../../phone-engine/src/engine';
import { createPhoneLoader, type PhoneLoader } from '../../src/lib/phone/loader';
import { fetchCodeData } from '../../src/lib/phone/phoneData';

const engineModule = { createEngine };

interface Overrides {
  readonly importEngine?: () => Promise<typeof engineModule>;
  readonly fetchData?: (code: string, again: boolean) => Promise<unknown>;
}

function makeLoader(overrides: Overrides = {}): PhoneLoader & { asked: string[] } {
  const asked: string[] = [];
  const loader = createPhoneLoader({
    importEngine: overrides.importEngine ?? ((): Promise<typeof engineModule> => Promise.resolve(engineModule)),
    fetchData: (code, again) => {
      asked.push(code);
      return overrides.fetchData?.(code, again) ?? Promise.resolve(codeData(code));
    },
    index,
    timeoutMs: 50,
  });
  return Object.assign(loader, { asked });
}

describe('createPhoneLoader', () => {
  it('loads the engine and the code of a country once, also when asked twice at the same time', async () => {
    const importEngine = vi.fn(() => Promise.resolve(engineModule));
    const loader = makeLoader({ importEngine });
    expect(loader.current()).toBeNull();
    const [first, second] = await Promise.all([loader.load('55'), loader.load('55')]);
    expect(first).not.toBeNull();
    expect(second).toBe(first);
    expect(loader.current()).toBe(first);
    expect(importEngine).toHaveBeenCalledTimes(1);
    expect(loader.asked).toEqual(['55']);
    await loader.load('55');
    expect(loader.asked).toEqual(['55']);
  });

  it('reads a number of another country by loading only its code', async () => {
    const loader = makeLoader();
    expect(await loader.parse('+33 6 12 34 56 78', 'BR', 'client')).toMatchObject({ ok: true, e164: '+33612345678', country: 'FR' });
    expect(loader.asked).toContain('33');
    expect(loader.asked).not.toContain('1');
  });

  it('never answers needsData to a screen', async () => {
    const loader = makeLoader();
    expect(await loader.parse('0033 6 12 34 56 78', 'BR', 'client')).not.toMatchObject({ reason: 'needsData' });
    expect(await loader.same('(11) 91234-5678', 'BR', '+33 6 12 34 56 78', 'BR', 'client')).toBe('different');
    expect(await loader.same('+5511912345678', 'BR', '11912345678', 'BR', 'client')).toBe('same');
  });

  it('answers engineUnavailable when the engine cannot load, and tries again the next time', async () => {
    let works = false;
    const loader = makeLoader({ importEngine: () => (works ? Promise.resolve(engineModule) : Promise.reject(new Error('offline'))) });
    expect(await loader.parse('11912345678', 'BR', 'client')).toEqual({ ok: false, reason: 'engineUnavailable' });
    expect(await loader.same('11912345678', 'BR', '11912345678', 'BR', 'client')).toBeNull();
    expect(loader.current()).toBeNull();
    works = true;
    expect(await loader.parse('11912345678', 'BR', 'client')).toMatchObject({ ok: true, e164: '+5511912345678' });
  });

  it('answers engineUnavailable when a data file cannot load, and asks past the cache the next time', async () => {
    const tries: boolean[] = [];
    const loader = makeLoader({
      fetchData: (code, again) => {
        tries.push(again);
        return again ? Promise.resolve(codeData(code)) : Promise.reject(new Error('lost'));
      },
    });
    expect(await loader.parse('11912345678', 'BR', 'client')).toMatchObject({ ok: false, reason: 'engineUnavailable' });
    expect(await loader.parse('11912345678', 'BR', 'client')).toMatchObject({ ok: true });
    expect(tries).toEqual([false, true]);
  });

  it('treats a file of another kind as a failure: the page of the site, another code, another shape', async () => {
    for (const wrong of ['<!doctype html>', null, [], {}, { version: 'x' }, codeData('33'), { ...codeData('55'), version: undefined }]) {
      const loader = makeLoader({ fetchData: () => Promise.resolve(wrong) });
      expect(await loader.load('55')).toBeNull();
      expect(loader.current()?.hasData('55') ?? false).toBe(false);
    }
  });

  it('a load that never ends is a failure, not an endless wait', async () => {
    const loader = makeLoader({ fetchData: () => new Promise(() => undefined) });
    expect(await loader.load('55')).toBeNull();
    const stuck = makeLoader({ importEngine: () => new Promise(() => undefined) });
    expect(await stuck.parse('11912345678', 'BR', 'client')).toMatchObject({ reason: 'engineUnavailable' });
  });
});

describe('fetchCodeData', () => {
  const answer = (body: string, type: string, status = 200): Response => new Response(body, { status, headers: { 'Content-Type': type } });

  it('asks our own site for the file of the code, with nothing about the person', async () => {
    const calls: [RequestInfo | URL, RequestInit | undefined][] = [];
    const fake: typeof fetch = (input, init) => {
      calls.push([input, init]);
      return Promise.resolve(answer(JSON.stringify(codeData('55')), 'application/json; charset=utf-8'));
    };
    expect(await fetchCodeData('55', false, fake)).toEqual(codeData('55'));
    await fetchCodeData('55', true, fake);
    expect(calls[0]?.[0]).toMatch(/^\/phone\/[\d.-]+\/55\.json$/);
    expect(calls[0]?.[1]).toMatchObject({ credentials: 'omit', referrerPolicy: 'no-referrer' });
    expect(calls[0]?.[1]?.body).toBeUndefined();
    expect(calls[1]?.[1]).toMatchObject({ cache: 'reload' });
  });

  it('refuses the page the site answers for a missing file (200 with index.html), and an error', async () => {
    await expect(fetchCodeData('55', false, () => Promise.resolve(answer('<!doctype html>', 'text/html; charset=utf-8')))).rejects.toThrow();
    await expect(fetchCodeData('55', false, () => Promise.resolve(answer('{}', 'application/json', 404)))).rejects.toThrow();
  });
});
