// D224 (W7e-1 to W7e-4): the camera did not start for the selfie. When it is blocked, the steps to allow it are the ones
// of the browser the page detects (device.ts): Safari on an iPhone, another browser or app on an iPhone (the switch is in
// the iPhone's Settings, under that app's name), Chrome or Samsung Internet on Android, and one generic line for
// anything else, never steps that could be wrong. A computer also gets the code to carry on on a phone.
//
// Every variant ends with the same two ways on: "Try again", and "Use the camera app": a file input with
// capture="user", which opens the phone's own front camera with no permission for the site. The photo it brings back is
// made the same square as the one taken here, with no metadata (lib/image.ts squarePhoto).

import type { JSX } from 'preact';
import { useRef, useState } from 'preact/hooks';

import { Button } from '../../../components/Button';
import { Icon } from '../../../components/Icon';
import { useT } from '../../../i18n';
import { PhotoError, squarePhoto } from '../../../lib/image';
import { MAX_SELFIE_BYTES, SELFIE_SIDE, type BrowserHelp, type CameraProblem } from './device';
import { PhoneHandoff } from './PhoneHandoff';

interface Props {
  readonly problem: CameraProblem;
  readonly browser: BrowserHelp;
  /** This looks like a computer: the code to open the page on a phone comes with the help. */
  readonly computer: boolean;
  readonly onRetry: () => void;
  /** The photo from the camera app, as a JPEG in base64. */
  readonly onPhoto: (photo: string) => void;
}

function steps(t: (key: string, params?: Record<string, string>) => string, browser: BrowserHelp): readonly string[] {
  switch (browser.kind) {
    case 'iosSafari':
      return [t('cl11.camera.iosSafari.1'), t('cl11.camera.iosSafari.2')];
    case 'iosApp':
      return [t('cl11.camera.iosApp.1'), t('cl11.camera.iosApp.2', { app: browser.app })];
    case 'android':
      return [t('cl11.camera.android.1'), t('cl11.camera.android.2')];
    case 'unknown':
      return [];
  }
}

export function CameraHelp({ problem, browser, computer, onRetry, onPhoto }: Props): JSX.Element {
  const t = useT();
  const input = useRef<HTMLInputElement>(null);
  const [working, setWorking] = useState(false);
  const [unusable, setUnusable] = useState<'unreadable' | 'tooBig' | null>(null);
  const list = problem === 'denied' ? steps(t, browser) : [];

  const picked = async (file: File | undefined): Promise<void> => {
    if (file === undefined) return;
    setWorking(true);
    setUnusable(null);
    try {
      const photo = await squarePhoto(file, SELFIE_SIDE, MAX_SELFIE_BYTES);
      onPhoto(photo.base64);
    } catch (error) {
      setUnusable(error instanceof PhotoError && error.reason === 'tooBig' ? 'tooBig' : 'unreadable');
    } finally {
      setWorking(false);
    }
  };

  return (
    <section class="card stack-sm" aria-labelledby="cl11-camera-title" data-testid="cl11-camera-help" data-browser={browser.kind} data-problem={problem}>
      <h2 class="strong" id="cl11-camera-title">
        {problem === 'denied' ? t('cl11.camera.title') : problem === 'none' ? t('cl11.selfie.none') : t('cl11.selfie.failed')}
      </h2>
      {problem !== 'denied' ? null : list.length === 0 ? (
        <p data-testid="cl11-camera-generic">{t('cl11.camera.generic')}</p>
      ) : (
        <>
          <p>{t('cl11.camera.intro')}</p>
          <ol class="camera-steps" data-testid="cl11-camera-steps">
            {list.map((line) => (
              <li key={line}>
                <bdi dir="auto">{line}</bdi>
              </li>
            ))}
          </ol>
        </>
      )}
      {computer && problem === 'denied' ? <PhoneHandoff url={window.location.href} /> : null}
      <Button variant="secondary" onClick={onRetry} testId="cl11-camera-retry">
        <Icon name="repeat" />
        {t('common.retry')}
      </Button>
      <Button
        variant="secondary"
        busy={working}
        onClick={() => {
          input.current?.click();
        }}
        testId="cl11-camera-app"
      >
        <Icon name="camera" />
        {t('cl11.camera.app')}
      </Button>
      <input
        ref={input}
        type="file"
        accept="image/*"
        capture="user"
        class="sr-only"
        tabIndex={-1}
        aria-hidden="true"
        data-testid="cl11-camera-input"
        onChange={(event) => {
          const field = event.currentTarget;
          void picked(field.files?.[0]).finally(() => {
            field.value = '';
          });
        }}
      />
      <p class="meta">{t('cl11.camera.appNote')}</p>
      {unusable === null ? null : (
        <p class="field-error" role="alert" data-testid="cl11-camera-unusable">
          <Icon name="alert" />
          <span>{t(unusable === 'tooBig' ? 'photo.err.tooBig' : 'photo.err.unreadable')}</span>
        </p>
      )}
    </section>
  );
}
