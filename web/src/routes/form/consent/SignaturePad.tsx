// F3, the finger signature (D191, canvas 13): a box three times wider than tall where she signs with her finger (or a
// mouse or pen), "Clear" to start again, and, for anyone who cannot draw (WCAG 2.5.1, a path gesture needs another
// way), "Sign with my typed name": her typed name then is the signature. The name above stays required either way.
//
// The drawing is an SVG path redrawn from the strokes, so it scales with the box and needs no canvas until it is
// sealed (signatureImage.ts). The box takes the finger (touch-action: none): signing does not scroll the page.

import type { JSX } from 'preact';
import { useRef } from 'preact/hooks';

import { Button } from '../../../components/Button';
import { Icon } from '../../../components/Icon';
import { useT } from '../../../i18n';
import { inkLength, MIN_INK } from './consentRules';
import { PAD_ASPECT, addPoint, padPoint, strokesPath } from './signature';
import type { Stroke } from './types';

interface Props {
  readonly strokes: readonly Stroke[];
  readonly onStrokes: (strokes: readonly Stroke[]) => void;
  readonly typed: boolean;
  readonly onTyped: (typed: boolean) => void;
  /** Her typed name, shown as the signature when she signs with it. */
  readonly name: string;
  readonly error?: string | undefined;
}

const VIEW_WIDTH = 300;
const VIEW_HEIGHT = VIEW_WIDTH / PAD_ASPECT;

export function SignaturePad({ strokes, onStrokes, typed, onTyped, name, error }: Props): JSX.Element {
  const t = useT();
  const drawing = useRef(false);
  // The latest strokes while a finger moves: events come faster than the page renders.
  const live = useRef<readonly Stroke[]>(strokes);
  live.current = drawing.current ? live.current : strokes;
  const signed = inkLength(strokes) >= MIN_INK;
  const errorId = error === undefined ? undefined : 'cl11-signature-error';

  const point = (event: PointerEvent): { x: number; y: number } => {
    const box = (event.currentTarget as HTMLElement).getBoundingClientRect();
    return padPoint(event.clientX, event.clientY, box);
  };

  const pad = typed ? (
    <div class="sig-pad sig-typed" data-testid="cl11-signature-typed">
      <bdi dir="auto" class="sig-typed-name">{name.trim() === '' ? t('cl11.sign.typedEmpty') : name.trim()}</bdi>
    </div>
  ) : (
    <div
      class="sig-pad"
      role="img"
      aria-label={signed ? t('cl11.sign.drawn') : t('cl11.sign.empty')}
      aria-describedby={errorId}
      aria-invalid={error === undefined ? undefined : 'true'}
      tabIndex={error === undefined ? undefined : -1}
      data-testid="cl11-signature-pad"
      data-signed={signed ? 'true' : 'false'}
      onPointerDown={(event) => {
        if (event.button !== 0) return;
        event.preventDefault();
        (event.currentTarget as HTMLElement).setPointerCapture(event.pointerId);
        drawing.current = true;
        live.current = addPoint(live.current, point(event), true);
        onStrokes(live.current);
      }}
      onPointerMove={(event) => {
        if (!drawing.current) return;
        const events = typeof event.getCoalescedEvents === 'function' ? event.getCoalescedEvents() : [];
        let next = live.current;
        for (const each of events.length > 0 ? events : [event]) {
          const box = (event.currentTarget as HTMLElement).getBoundingClientRect();
          next = addPoint(next, padPoint(each.clientX, each.clientY, box), false);
        }
        live.current = next;
        onStrokes(next);
      }}
      onPointerUp={() => {
        drawing.current = false;
      }}
      onPointerCancel={() => {
        drawing.current = false;
      }}
    >
      <svg viewBox={`0 0 ${String(VIEW_WIDTH)} ${String(VIEW_HEIGHT)}`} preserveAspectRatio="none" aria-hidden="true" focusable="false">
        <path class="sig-ink" d={strokesPath(strokes, VIEW_WIDTH, VIEW_HEIGHT)} />
      </svg>
      {strokes.length === 0 ? (
        <span class="sig-hint" aria-hidden="true">
          {t('cl11.sign.hint')}
        </span>
      ) : null}
      <span class="sig-line" aria-hidden="true" />
    </div>
  );

  return (
    <div class="stack-sm" data-testid="cl11-signature">
      <div class="sig-head">
        <span class="legend" id="cl11-signature-label">
          {t('cl11.sign.label')}
        </span>
        {!typed && strokes.length > 0 ? (
          <Button variant="link" onClick={() => { onStrokes([]); }} testId="cl11-signature-clear">
            {t('cl11.sign.clear')}
          </Button>
        ) : null}
      </div>
      {pad}
      {error === undefined ? null : (
        <p class="field-error" id={errorId} role="alert">
          <Icon name="alert" />
          <span>{error}</span>
        </p>
      )}
      <Button
        variant="link"
        onClick={() => {
          onTyped(!typed);
        }}
        testId="cl11-signature-mode"
      >
        {typed ? t('cl11.sign.draw') : t('cl11.sign.typed')}
      </Button>
    </div>
  );
}
