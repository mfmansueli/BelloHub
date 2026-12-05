// F3, the selfie taken now (D191, canvas 13): the front camera inside the page (getUserMedia, facing the person),
// never the gallery, so the photo is of whoever is signing at that moment. For a client under 18 the guardian who signs
// takes it. The preview is mirrored like a mirror; the photo is kept the right way round, as the centre square, at most
// 720 px, re-encoded with no metadata (lib/image.ts canvasJpeg). The camera stops as soon as the photo is taken, when
// she leaves the step, and when the page goes. On a computer the page first offers to continue on a phone.

import type { JSX } from 'preact';
import { useEffect, useRef, useState } from 'preact/hooks';

import { Button } from '../../../components/Button';
import { StatusLine } from '../../../components/Feedback';
import { Icon } from '../../../components/Icon';
import { useT } from '../../../i18n';
import { canvasJpeg } from '../../../lib/image';
import { MAX_SELFIE_BYTES, SELFIE_SIDE, cameraProblem, looksLikeComputer, pointerSignals, selfieCrop, type CameraProblem } from './device';
import { PhoneHandoff } from './PhoneHandoff';

interface Props {
  /** The selfie taken (a JPEG as base64), or null. */
  readonly photo: string | null;
  readonly onPhoto: (photo: string | null) => void;
  /** Her professional's first name: only she can see it. */
  readonly name: string;
  readonly forMinor: boolean;
  readonly error?: string | undefined;
}

type Stage = { readonly kind: 'ready' } | { readonly kind: 'starting' } | { readonly kind: 'live' } | { readonly kind: 'problem'; readonly problem: CameraProblem };

function stop(stream: MediaStream | null): void {
  for (const track of stream?.getTracks() ?? []) track.stop();
}

export function SelfieCamera({ photo, onPhoto, name, forMinor, error }: Props): JSX.Element {
  const t = useT();
  const video = useRef<HTMLVideoElement>(null);
  const stream = useRef<MediaStream | null>(null);
  const [stage, setStage] = useState<Stage>({ kind: 'ready' });
  const [computer] = useState(() => looksLikeComputer(pointerSignals()));
  // "Take" waits for the first frame: a tap before it would take nothing (a slow camera, a busy phone).
  const [framed, setFramed] = useState(false);

  // The camera never outlives the step.
  useEffect(
    () => () => {
      stop(stream.current);
      stream.current = null;
    },
    [],
  );

  const start = async (): Promise<void> => {
    setFramed(false);
    setStage({ kind: 'starting' });
    const media = typeof navigator === 'undefined' ? undefined : navigator.mediaDevices;
    if (media === undefined || typeof media.getUserMedia !== 'function') {
      setStage({ kind: 'problem', problem: 'none' });
      return;
    }
    try {
      const opened = await media.getUserMedia({ audio: false, video: { facingMode: 'user', width: { ideal: 1280 }, height: { ideal: 1280 } } });
      // A camera that says it faces away is not the selfie camera (a phone that ignored the request).
      const facing = opened.getVideoTracks()[0]?.getSettings().facingMode;
      if (facing === 'environment') {
        stop(opened);
        setStage({ kind: 'problem', problem: 'none' });
        return;
      }
      stream.current = opened;
      setStage({ kind: 'live' });
      const element = video.current;
      if (element !== null) {
        element.srcObject = opened;
        await element.play().catch(() => undefined);
      }
    } catch (caught) {
      setStage({ kind: 'problem', problem: cameraProblem(caught) });
    }
  };

  // The video element appears with the live stage: attach the stream once it is there.
  useEffect(() => {
    const element = video.current;
    if (stage.kind === 'live' && element !== null && element.srcObject !== stream.current) {
      element.srcObject = stream.current;
      void element.play().catch(() => undefined);
    }
  }, [stage]);

  const take = (): void => {
    const element = video.current;
    if (element === null || element.videoWidth === 0) return;
    const crop = selfieCrop(element.videoWidth, element.videoHeight);
    const side = Math.min(SELFIE_SIDE, crop.side);
    const canvas = document.createElement('canvas');
    canvas.width = side;
    canvas.height = side;
    const context = canvas.getContext('2d');
    if (context === null) return;
    context.drawImage(element, crop.x, crop.y, crop.side, crop.side, 0, 0, side, side);
    const jpeg = canvasJpeg(canvas, MAX_SELFIE_BYTES);
    if (jpeg === null) return;
    stop(stream.current);
    stream.current = null;
    setStage({ kind: 'ready' });
    onPhoto(jpeg.base64);
  };

  const retake = (): void => {
    onPhoto(null);
    void start();
  };

  const problemText = (problem: CameraProblem): string => t(problem === 'denied' ? 'cl11.selfie.denied' : problem === 'none' ? 'cl11.selfie.none' : 'cl11.selfie.failed');

  return (
    <div class="stack" data-testid="cl11-selfie">
      <p class="lead">{forMinor ? t('cl11.selfie.whyGuardian', { name }) : t('cl11.selfie.why', { name })}</p>
      {computer && photo === null && stage.kind !== 'live' ? <PhoneHandoff url={window.location.href} /> : null}
      <div class="selfie-frame" data-stage={photo === null ? stage.kind : 'taken'}>
        {photo !== null ? (
          <img class="selfie-image" src={`data:image/jpeg;base64,${photo}`} alt={t('cl11.selfie.alt')} data-testid="cl11-selfie-image" />
        ) : stage.kind === 'live' ? (
          <video
            ref={video}
            class="selfie-video"
            autoPlay
            playsInline
            muted
            aria-hidden="true"
            onLoadedData={() => { setFramed(true); }}
            onPlaying={() => { setFramed(true); }}
            data-testid="cl11-selfie-video"
          />
        ) : (
          <span class="selfie-placeholder" aria-hidden="true">
            <Icon name="user" />
          </span>
        )}
        {photo === null && stage.kind === 'live' ? <span class="selfie-guide" aria-hidden="true" /> : null}
      </div>
      {photo === null && stage.kind === 'live' ? <p class="meta center">{t('cl11.selfie.frame')}</p> : null}
      {stage.kind === 'problem' && photo === null ? (
        <p class="field-error" role="alert" data-testid="cl11-selfie-problem" data-problem={stage.problem}>
          <Icon name="alert" />
          <span>{problemText(stage.problem)}</span>
        </p>
      ) : null}
      {error === undefined || photo !== null || stage.kind === 'problem' ? null : (
        <p class="field-error" role="alert" data-testid="cl11-selfie-error">
          <Icon name="alert" />
          <span>{error}</span>
        </p>
      )}
      {photo !== null ? (
        <Button variant="secondary" onClick={retake} testId="cl11-selfie-retake">
          <Icon name="repeat" />
          {t('cl11.selfie.retake')}
        </Button>
      ) : stage.kind === 'live' ? (
        <Button variant="secondary" busy={!framed} onClick={take} testId="cl11-selfie-take">
          <Icon name="camera" />
          {t('cl11.selfie.take')}
        </Button>
      ) : (
        <Button variant="secondary" busy={stage.kind === 'starting'} onClick={() => { void start(); }} testId="cl11-selfie-start">
          <Icon name="camera" />
          {stage.kind === 'problem' ? t('common.retry') : computer ? t('cl11.selfie.here') : t('cl11.selfie.start')}
        </Button>
      )}
      <p class="meta">{t('cl11.selfie.only')}</p>
      <StatusLine tone="success" icon="lock">
        {t('cl11.selfie.sealed', { name })}
      </StatusLine>
    </div>
  );
}
