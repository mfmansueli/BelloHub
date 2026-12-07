// Form import fidelity (C5): a signature step of her own form. Her document's words, exactly as she imported them, in
// a card the client reads; then her full name and her finger signature (or her typed name, for anyone who cannot
// draw: WCAG 2.5.1), with the consent page's own pad. The drawing becomes a PNG and the words' SHA-256 travels with it
// when she continues (CustomFormPage), sealed inside the form's answer like every other answer.

import type { JSX } from 'preact';

import { TextField } from '../../components/Field';
import { useT } from '../../i18n';
import { MAX_NAME } from './consent/consentRules';
import { SignaturePad } from './consent/SignaturePad';
import type { Stroke } from './consent/types';

/** What she has filled in on a signature step, in memory only. */
export interface SignDraft {
  readonly name: string;
  readonly strokes: readonly Stroke[];
  readonly typed: boolean;
}

export const EMPTY_SIGN: SignDraft = { name: '', strokes: [], typed: false };

interface Props {
  /** The words she signs: the question's text. */
  readonly text: string;
  readonly draft: SignDraft;
  readonly onDraft: (draft: SignDraft) => void;
  /** "Continue" was pressed with no name, or with nothing drawn. */
  readonly missing: 'name' | 'signature' | null;
}

export function SignatureStep({ text, draft, onDraft, missing }: Props): JSX.Element {
  const t = useT();
  return (
    <div class="stack" data-testid="cl10-signature">
      <div class="well sig-words" data-testid="cl10-signature-text">
        <bdi dir="auto">{text}</bdi>
      </div>
      <TextField label={t('cl11.signerName')} id="cl10-signer-name" autoComplete="name" value={draft.name} onInput={(name) => { onDraft({ ...draft, name }); }} maxLength={MAX_NAME} sensitive error={missing === 'name' ? t('cl11.err.name') : undefined} testId="cl10-signer-name" />
      <SignaturePad
        strokes={draft.strokes}
        onStrokes={(strokes) => { onDraft({ ...draft, strokes }); }}
        typed={draft.typed}
        onTyped={(typed) => { onDraft({ ...draft, typed }); }}
        name={draft.name}
        error={missing === 'signature' ? t('cl11.err.signature') : undefined}
      />
    </div>
  );
}
