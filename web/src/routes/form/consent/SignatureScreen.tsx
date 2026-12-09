// D223 (W7-assinar, W7-assinar-retrato): the signature on its own screen, never inside a scroll. The pad fills the
// screen's width with its baseline and her name under it; "Clear" and "Done" sit beside it, away from the edges (the
// island on one side, the home gesture below). Lying down is the main layout; standing up, a short hint with a phone
// that turns suggests it ("Turn your phone for more room"). A web page cannot turn the phone itself, and not every
// client will, so the pad works standing up too. The pad keeps its proportions (three times wider than tall) in both,
// and the strokes are kept in its own units (signature.ts), so turning the phone keeps the drawing, scaled.
//
// The same screen serves a consent (ConsentPage) and the signature at the end of a form (W5, CustomFormPage).
// "Cancel" leaves what was there before; "Done" hands the new strokes (or the typed name) back. For anyone who cannot
// draw (WCAG 2.5.1), "I can't draw: type my name" makes her typed name the signature.

import type { JSX } from 'preact';
import { useRef, useState } from 'preact/hooks';

import { Button } from '../../../components/Button';
import { Icon } from '../../../components/Icon';
import { useDocumentTitle } from '../../../components/Layout';
import { useT } from '../../../i18n';
import { useStepFocus } from '../useStepFocus';
import { inkLength, MIN_INK } from './consentRules';
import { PAD_ASPECT, addPoint, padPoint, strokesPath } from './signature';
import type { Stroke } from './types';

export interface SignatureValue {
  readonly strokes: readonly Stroke[];
  readonly typed: boolean;
}

interface Props {
  /** What was signed before, if anything: "Cancel" keeps it. */
  readonly value: SignatureValue;
  /** Her full name as she typed it on the page: written under the line, and the signature when she types it. */
  readonly name: string;
  readonly onDone: (value: SignatureValue) => void;
  readonly onCancel: () => void;
}

const VIEW_WIDTH = 300;
const VIEW_HEIGHT = VIEW_WIDTH / PAD_ASPECT;

export function SignatureScreen({ value, name, onDone, onCancel }: Props): JSX.Element {
  const t = useT();
  const [strokes, setStrokes] = useState<readonly Stroke[]>(value.strokes);
  const [typed, setTyped] = useState(value.typed);
  const [tried, setTried] = useState(false);
  const drawing = useRef(false);
  // The latest strokes while a finger moves: events come faster than the page renders.
  const live = useRef<readonly Stroke[]>(strokes);
  live.current = drawing.current ? live.current : strokes;
  const named = name.trim();
  const signed = typed ? named !== '' : inkLength(strokes) >= MIN_INK;
  const missing = signed ? null : typed ? t('cl11.err.name') : t('cl11.err.signature');
  useStepFocus('signature');
  useDocumentTitle(t('cl11.sign.label'));

  const point = (event: PointerEvent): { x: number; y: number } => padPoint(event.clientX, event.clientY, (event.currentTarget as HTMLElement).getBoundingClientRect());

  const done = (): void => {
    onDone({ strokes: typed ? [] : strokes, typed });
  };

  const pad = typed ? (
    <div class="sig-pad sig-typed" data-testid="cl11-signature-typed">
      <bdi dir="auto" class="sig-typed-name">{named === '' ? t('cl11.sign.typedEmpty') : named}</bdi>
      <span class="sig-line" aria-hidden="true" />
    </div>
  ) : (
    <div
      class="sig-pad"
      role="img"
      aria-label={signed ? t('cl11.sign.drawn') : t('cl11.sign.empty')}
      aria-describedby={tried && missing !== null ? 'cl11-signature-error' : undefined}
      data-testid="cl11-signature-pad"
      data-signed={signed ? 'true' : 'false'}
      onPointerDown={(event) => {
        if (event.button !== 0) return;
        event.preventDefault();
        (event.currentTarget as HTMLElement).setPointerCapture(event.pointerId);
        drawing.current = true;
        setTried(false);
        live.current = addPoint(live.current, point(event), true);
        setStrokes(live.current);
      }}
      onPointerMove={(event) => {
        if (!drawing.current) return;
        const events = typeof event.getCoalescedEvents === 'function' ? event.getCoalescedEvents() : [];
        const box = (event.currentTarget as HTMLElement).getBoundingClientRect();
        let next = live.current;
        for (const each of events.length > 0 ? events : [event]) next = addPoint(next, padPoint(each.clientX, each.clientY, box), false);
        live.current = next;
        setStrokes(next);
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
    <div class="sig-screen" data-testid="cl11-signature-screen">
      <main id="main" class="sig-main" tabIndex={-1}>
        <div class="sig-top">
          <h1 id="page-title" class="sig-title" tabIndex={-1}>
            {t('cl11.sign.label')}
          </h1>
          <Button variant="link" onClick={onCancel} testId="cl11-signature-cancel">
            {t('common.cancel')}
          </Button>
        </div>
        <p class="sig-turn meta" data-testid="cl11-signature-turn">
          <svg class="sig-turn-phone" viewBox="0 0 24 24" aria-hidden="true" focusable="false">
            <rect x="7" y="3" width="10" height="18" rx="2.2" />
            <path d="M11 18h2" />
          </svg>
          <span>{t('cl11.sign.turn')}</span>
        </p>
        <div class="sig-stage">
          <div class="sig-box">
            {pad}
            {named === '' || typed ? null : (
              <bdi dir="auto" class="sig-name meta" data-testid="cl11-signature-name">
                {named}
              </bdi>
            )}
          </div>
        </div>
        <div class="sig-actions">
          <p class="field-error sig-error" id="cl11-signature-error" role="status" data-testid="cl11-signature-missing">
            {tried && missing !== null ? (
              <>
                <Icon name="alert" />
                <span>{missing}</span>
              </>
            ) : null}
          </p>
          <Button
            variant="link"
            onClick={() => {
              setTyped(!typed);
              setTried(false);
            }}
            testId="cl11-signature-mode"
          >
            {typed ? t('cl11.sign.draw') : t('cl11.sign.typed')}
          </Button>
          {!typed && strokes.length > 0 ? (
            <Button
              variant="secondary"
              inline
              onClick={() => {
                setStrokes([]);
              }}
              testId="cl11-signature-clear"
            >
              {t('cl11.sign.clear')}
            </Button>
          ) : null}
          <Button
            inline
            disabled={!signed}
            onDisabledPress={() => {
              setTried(true);
            }}
            onClick={done}
            describedBy={tried && missing !== null ? 'cl11-signature-error' : undefined}
            testId="cl11-signature-done"
          >
            {t('cl11.sign.done')}
          </Button>
        </div>
      </main>
    </div>
  );
}

/** The signature as a small picture on the page once it is done (W7-feito): the strokes, or her typed name. */
export function SignatureThumb({ value, name }: { readonly value: SignatureValue; readonly name: string }): JSX.Element {
  return (
    <span class="sig-thumb" aria-hidden="true">
      {value.typed ? (
        <bdi dir="auto" class="sig-thumb-name">
          {name.trim()}
        </bdi>
      ) : (
        <svg viewBox={`0 0 ${String(VIEW_WIDTH)} ${String(VIEW_HEIGHT)}`} preserveAspectRatio="none" focusable="false">
          <path class="sig-ink" d={strokesPath(value.strokes, VIEW_WIDTH, VIEW_HEIGHT)} />
        </svg>
      )}
    </span>
  );
}
