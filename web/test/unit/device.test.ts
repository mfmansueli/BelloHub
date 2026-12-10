// D224 (W7e-1 to W7e-4): the camera help names the steps of the browser the page detects, from its user agent alone.
// Never an iPhone or Safari by default: an Android phone, another iPhone browser and anything unknown each get their
// own words, and anything the page does not recognise gets one generic line (no steps that could be wrong).

import { describe, expect, it } from 'vitest';

import { browserHelpOf, cameraProblem, looksLikeComputer } from '../../src/routes/form/consent/device';

const UA = {
  iphoneSafari: 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Mobile/15E148 Safari/604.1',
  iphoneChrome: 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/142.0.7444.46 Mobile/15E148 Safari/604.1',
  iphoneFirefox: 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) FxiOS/145.0 Mobile/15E148 Safari/605.1.15',
  iphoneEdge: 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.0 EdgiOS/142.0.3595.53 Mobile/15E148 Safari/605.1.15',
  iphoneInstagram: 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 Instagram 404.0.0.30.70 (iPhone16,1; iOS 26_1; pt_BR; pt; scale=3.00; 1179x2556)',
  iphoneWebView: 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148',
  ipadDesktop: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15',
  macSafari: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.1 Safari/605.1.15',
  androidChrome: 'Mozilla/5.0 (Linux; Android 15; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Mobile Safari/537.36',
  androidSamsung: 'Mozilla/5.0 (Linux; Android 14; SM-S921B) AppleWebKit/537.36 (KHTML, like Gecko) SamsungBrowser/28.0 Chrome/130.0.0.0 Mobile Safari/537.36',
  androidWebView: 'Mozilla/5.0 (Linux; Android 15; Pixel 7 Build/AP3A; wv) AppleWebKit/537.36 (KHTML, like Gecko) Version/4.0 Chrome/142.0.0.0 Mobile Safari/537.36',
  androidFirefox: 'Mozilla/5.0 (Android 15; Mobile; rv:145.0) Gecko/145.0 Firefox/145.0',
  androidOpera: 'Mozilla/5.0 (Linux; Android 15; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Mobile Safari/537.36 OPR/92.0.0.0',
  windowsChrome: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/142.0.0.0 Safari/537.36',
} as const;

describe('the camera help per browser (W7e)', () => {
  it('Safari on an iPhone: aA › Website Settings (W7e-1)', () => {
    expect(browserHelpOf({ userAgent: UA.iphoneSafari, touchPoints: 5 })).toEqual({ kind: 'iosSafari' });
  });

  it('another browser or app on an iPhone: the iPhone Settings, under its own name (W7e-2)', () => {
    expect(browserHelpOf({ userAgent: UA.iphoneChrome, touchPoints: 5 })).toEqual({ kind: 'iosApp', app: 'Chrome' });
    expect(browserHelpOf({ userAgent: UA.iphoneFirefox, touchPoints: 5 })).toEqual({ kind: 'iosApp', app: 'Firefox' });
    // Edge says "Version/" like Safari: its own token wins.
    expect(browserHelpOf({ userAgent: UA.iphoneEdge, touchPoints: 5 })).toEqual({ kind: 'iosApp', app: 'Edge' });
    expect(browserHelpOf({ userAgent: UA.iphoneInstagram, touchPoints: 5 })).toEqual({ kind: 'iosApp', app: 'Instagram' });
    // A web view that does not name its app: no steps that could name the wrong one, the generic line.
    expect(browserHelpOf({ userAgent: UA.iphoneWebView, touchPoints: 5 })).toEqual({ kind: 'unknown' });
  });

  it('an iPad that asks for desktop pages is still iOS; a Mac is not', () => {
    expect(browserHelpOf({ userAgent: UA.ipadDesktop, touchPoints: 5 })).toEqual({ kind: 'iosSafari' });
    expect(browserHelpOf({ userAgent: UA.macSafari, touchPoints: 0 })).toEqual({ kind: 'unknown' });
  });

  it('Chrome or Samsung Internet on Android: the icon beside the address › Permissions (W7e-3)', () => {
    expect(browserHelpOf({ userAgent: UA.androidChrome, touchPoints: 5 })).toEqual({ kind: 'android' });
    expect(browserHelpOf({ userAgent: UA.androidSamsung, touchPoints: 5 })).toEqual({ kind: 'android' });
  });

  it('anything else gets the generic line, never steps that could be wrong (W7e-4)', () => {
    for (const userAgent of [UA.androidWebView, UA.androidFirefox, UA.androidOpera, UA.windowsChrome, UA.macSafari, '']) {
      expect(browserHelpOf({ userAgent, touchPoints: 0 })).toEqual({ kind: 'unknown' });
    }
  });

  it('a denied camera is told apart from a missing one and from any other failure', () => {
    expect(cameraProblem({ name: 'NotAllowedError' })).toBe('denied');
    expect(cameraProblem({ name: 'NotFoundError' })).toBe('none');
    expect(cameraProblem(new Error('boom'))).toBe('failed');
  });

  it('a computer is a fine pointer with no touch', () => {
    expect(looksLikeComputer({ finePointer: true, touchPoints: 0 })).toBe(true);
    expect(looksLikeComputer({ finePointer: true, touchPoints: 5 })).toBe(false);
  });
});
