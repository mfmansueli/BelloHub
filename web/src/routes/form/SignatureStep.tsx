// Form import fidelity (C5) and D232 (W5): a signature step of her own form. Her document's words, exactly as she
// imported them, in a card the client reads; then her full name, and the signature as a row ("Signature: tap to
// sign") that opens the same full-screen signature as a consent (SignatureScreen), never a pad inside the scroll. Back
// from it, the row shows the signature with "Redo". The drawing becomes a PNG and the words' SHA-256 travels with it
// when she continues (CustomFormPage), sealed inside the form's answer like every other answer.

import type { JSX } from 'preact';

import { Button } from '../../components/Button';
import { TextField } from '../../components/Field';
import { Icon } from '../../components/Icon';
import { useT } from '../../i18n';
import { MAX_NAME, MIN_INK, inkLength } from './consent/consentRules';
import { SignatureThumb } from './consent/SignatureScreen';
import type { Stroke } from './consent/types';

/** What she has filled in on a signature step, in memory only. */
export interface SignDraft {
  readonly name: string;
  readonly strokes: readonly Stroke[];
  readonly typed: boolean;
}

export const EMPTY_SIGN: SignDraft = { name: '', strokes: [], typed: false };

/** What a signature step still needs, in the order of the step: the name, then the signature. */
export function signMissing(draft: SignDraft): 'name' | 'signature' | null {
  if (draft.name.trim() === '') return 'name';
  return draft.typed || inkLength(draft.strokes) >= MIN_INK ? null : 'signature';
}

interface Props {
  /** The words she signs: the question's text. */
  readonly text: string;
  readonly draft: SignDraft;
  readonly onDraft: (draft: SignDraft) => void;
  /** Opens the signature's own screen. */
  readonly onSign: () => void;
  /** "Continue" was pressed with no name, or with nothing drawn. */
  readonly missing: 'name' | 'signature' | null;
}

export function SignatureStep({ text, draft, onDraft, onSign, missing }: Props): JSX.Element {
  const t = useT();
  const signed = draft.typed ? draft.name.trim() !== '' : inkLength(draft.strokes) >= MIN_INK;
  const error = missing === 'signature' ? t('cl11.err.signature') : undefined;
  return (
    <div class="stack" data-testid="cl10-signature">
      <div class="well sig-words" data-testid="cl10-signature-text">
        <bdi dir="auto">{text}</bdi>
      </div>
      <TextField label={t('cl11.signerName')} id="cl10-signer-name" autoComplete="name" value={draft.name} onInput={(name) => { onDraft({ ...draft, name }); }} maxLength={MAX_NAME} sensitive error={missing === 'name' ? t('cl11.err.name') : undefined} testId="cl10-signer-name" />
      {signed ? (
        <div class="card card-flush list">
          <div class="list-row sign-row">
            <SignatureThumb value={{ strokes: draft.strokes, typed: draft.typed }} name={draft.name} />
            <div class="grow">
              <span class="strong">{t('cl11.sign.row')}</span>
              <span class="meta">{t('cl11.sign.ready')}</span>
            </div>
            <Button variant="link" onClick={onSign} testId="cl10-signature-redo">
              {t('cl11.redo')}
              <span class="sr-only"> {t('cl11.sign.row')}</span>
            </Button>
          </div>
        </div>
      ) : (
        <button
          type="button"
          class="card list-row sign-row row-button"
          aria-invalid={error === undefined ? undefined : 'true'}
          aria-describedby={error === undefined ? undefined : 'cl10-signature-error'}
          onClick={onSign}
          data-testid="cl10-signature-row"
        >
          <span class="sign-row-icon" aria-hidden="true">
            <Icon name="sign" />
          </span>
          <span class="grow">
            <span class="strong">{t('cl11.sign.row')}</span>
            <span class="meta">{t('cl11.sign.rowHint')}</span>
          </span>
          <Icon name="chevron" />
        </button>
      )}
      {error === undefined ? null : (
        <p class="field-error" id="cl10-signature-error" role="alert">
          <Icon name="alert" />
          <span>{error}</span>
        </p>
      )}
    </div>
  );
}
