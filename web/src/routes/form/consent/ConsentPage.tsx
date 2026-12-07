// F3, a consent by link (forms plan G3, canvas 9, 12.3 and 13; D191). The client reads her professional's text exactly
// as she wrote it, says who will be seen (herself, or someone under 18: then she signs as the guardian, D17), writes
// her full name, ticks "I have read and agree" (unticked at the start) and signs with her finger. When the consent
// asks for it, a second step takes a selfie now with the front camera. "Sign" hands everything to the page that seals
// it (`onSign`); nothing here stores or sends anything, and nothing she typed or drew leaves the component otherwise.

import type { ComponentChildren, JSX } from 'preact';
import { useEffect, useState } from 'preact/hooks';

import type { LinkVisit, ProfessionalLite, PublicConsent } from '../../../api/types';
import { Button, ExternalLink } from '../../../components/Button';
import { Segmented } from '../../../components/Choices';
import { StatusLine } from '../../../components/Feedback';
import { TextField } from '../../../components/Field';
import { ProHeader, Screen, Title, useDocumentTitle } from '../../../components/Layout';
import { TickBox } from '../../../components/TickBox';
import { useI18n } from '../../../i18n';
import type { ConsentState } from '../payload';
import { focusFirstInvalid } from '../../../lib/focusInvalid';
import { VisitLine } from '../VisitLine';
import { useStepFocus } from '../useStepFocus';
import { EMPTY_CONSENT, MAX_NAME, consentProblems, hasConsentDraft, signedConsent, stepsOf, type ConsentProblem } from './consentRules';
import { SelfieCamera } from './SelfieCamera';
import { signaturePng, typedSignaturePng } from './signatureImage';
import { SignaturePad } from './SignaturePad';
import type { ConsentDraft, GuardianRelation } from './types';

interface Props {
  readonly professional: ProfessionalLite;
  readonly consent: PublicConsent;
  /** Her original file (a PDF), when she shared it with the consent. */
  readonly originalUrl?: string | undefined;
  /** The visit the link was sent for (plan D1). */
  readonly visit?: LinkVisit | undefined;
  /** The step shown (the selfie is step 2) and the way to another: the browser's history holds them (formHistory). */
  readonly step: 1 | 2;
  readonly onStep: (step: 1 | 2) => void;
  /** The page is sealing and sending what she signed. */
  readonly busy: boolean;
  /** The sending page's own notice when the send failed (try again, the key, the link ended). */
  readonly problem?: ComponentChildren;
  /** A line above the title on the first step: what came before (G7: "Your health form was sent"). */
  readonly lead?: ComponentChildren;
  /** She signed: F1's state, complete, ready to be sealed. */
  readonly onSign: (signed: ConsentState) => void;
  /** Tells the page whether leaving would lose something she wrote, drew or took. */
  readonly onDraft?: (hasDraft: boolean) => void;
}

const RELATIONS: readonly GuardianRelation[] = ['mother', 'father', 'otherGuardian'];
const RELATION_KEYS: Readonly<Record<GuardianRelation, string>> = {
  mother: 'cl11.relation.mother',
  father: 'cl11.relation.father',
  otherGuardian: 'cl11.relation.guardian',
};
const PROBLEM_KEYS: Readonly<Record<ConsentProblem, string>> = {
  relation: 'cl11.err.relation',
  signerName: 'cl11.err.name',
  agree: 'cl11.err.agree',
  signature: 'cl11.err.signature',
  selfie: 'cl11.err.selfie',
};

export function ConsentPage({ professional, consent, originalUrl, visit, step, onStep, busy, problem, lead, onSign, onDraft }: Props): JSX.Element {
  const { t } = useI18n();
  const [draft, setDraft] = useState<ConsentDraft>(EMPTY_CONSENT);
  const [tried, setTried] = useState<1 | 2 | null>(null);
  const total = stepsOf(consent);
  const name = professional.firstName;
  useStepFocus(`consent-${String(step)}`);
  useDocumentTitle(consent.title);
  const drafted = hasConsentDraft(draft);
  useEffect(() => {
    onDraft?.(drafted);
  }, [drafted, onDraft]);

  const set = (change: Partial<ConsentDraft>): void => {
    setDraft((current) => ({ ...current, ...change }));
  };
  const problems = consentProblems(draft, consent, step === 2);
  const shown = (which: ConsentProblem): string | undefined => (tried !== null && problems.includes(which) ? t(PROBLEM_KEYS[which]) : undefined);

  const sign = (): void => {
    if (problems.length > 0) {
      setTried(step);
      window.requestAnimationFrame(focusFirstInvalid);
      return;
    }
    const png = draft.typedSignature ? typedSignaturePng(draft.signerName) : signaturePng(draft.strokes);
    const signed = signedConsent(draft, consent, png);
    if (signed !== null) onSign(signed);
  };

  const next = (): void => {
    if (problems.length > 0) {
      setTried(1);
      window.requestAnimationFrame(focusFirstInvalid);
      return;
    }
    setTried(null);
    onStep(2);
  };

  const top = (
    <header class="topbar">
      <ProHeader professional={professional} />
    </header>
  );
  const signButton = (
    <Button busy={busy} onClick={sign} testId="cl11-sign">
      {t('cl11.sign')}
    </Button>
  );

  if (step === 2) {
    return (
      <Screen
        top={top}
        bar={
          <>
            {signButton}
            <Button variant="tertiary" disabled={busy} onClick={() => { onStep(1); }} testId="cl11-back">
              {t('common.back')}
            </Button>
          </>
        }
      >
        <div>
          <p class="meta" data-testid="cl11-step">{t('common.step', { current: 2, total })}</p>
          <Title>{t('cl11.selfie.title')}</Title>
        </div>
        <SelfieCamera photo={draft.selfie} onPhoto={(selfie) => { set({ selfie }); }} name={name} forMinor={draft.forMinor} error={shown('selfie')} />
        {problem}
      </Screen>
    );
  }

  return (
    <Screen
      top={top}
      bar={
        total === 2 ? (
          <Button onClick={next} testId="cl11-continue">
            {t('common.continue')}
          </Button>
        ) : (
          signButton
        )
      }
    >
      {lead}
      <div>
        {total === 2 ? <p class="meta" data-testid="cl11-step">{t('common.step', { current: 1, total })}</p> : null}
        <Title>
          <bdi dir="auto">{consent.title}</bdi>
        </Title>
      </div>
      <VisitLine startsAt={visit?.startsAt} timeZone={visit?.timeZone} />
      <section class="card consent-text" aria-label={t('cl11.text.label', { name })} data-testid="cl11-text">
        {/* Her words, exactly as she wrote them: line breaks kept, her language's direction. */}
        <p dir="auto">{consent.text}</p>
      </section>
      {originalUrl === undefined ? null : (
        <ExternalLink href={originalUrl} class="link-button" testId="cl11-original">
          {t('cl11.original')}
        </ExternalLink>
      )}
      <div class="stack">
        <p class="legend" id="cl11-who-label">
          {t('cl11.who.legend')}
        </p>
        <Segmented
          name="cl11-who"
          legend={t('cl11.who.legend')}
          labelledBy="cl11-who-label"
          value={draft.forMinor ? 'minor' : 'me'}
          options={[
            { value: 'me', label: t('cl11.who.me') },
            { value: 'minor', label: t('cl11.who.minor') },
          ]}
          onChange={(value) => {
            set({ forMinor: value === 'minor' });
          }}
          testId="cl11-who"
        />
        {draft.forMinor ? (
          <>
            <TextField label={t('cl11.guardianName')} id="cl11-signer-name" autoComplete="name" value={draft.signerName} onInput={(signerName) => { set({ signerName }); }} maxLength={MAX_NAME} sensitive error={shown('signerName')} testId="cl11-signer-name" />
            <div role="group" aria-labelledby="cl11-relation-label" aria-invalid={shown('relation') === undefined ? undefined : 'true'} tabIndex={-1} class="stack-sm">
              <p class="legend" id="cl11-relation-label">
                {t('cl11.relation.legend')}
              </p>
              <Segmented
                name="cl11-relation"
                legend={t('cl11.relation.legend')}
                labelledBy="cl11-relation-label"
                describedBy={shown('relation') === undefined ? undefined : 'cl11-relation-error'}
                value={draft.relation}
                options={RELATIONS.map((relation) => ({ value: relation, label: t(RELATION_KEYS[relation]) }))}
                onChange={(relation) => {
                  set({ relation });
                }}
                testId="cl11-relation"
              />
              {shown('relation') === undefined ? null : (
                <p class="field-error" id="cl11-relation-error" role="alert">
                  <span>{shown('relation')}</span>
                </p>
              )}
            </div>
          </>
        ) : (
          <TextField label={t('cl11.signerName')} id="cl11-signer-name" autoComplete="name" value={draft.signerName} onInput={(signerName) => { set({ signerName }); }} maxLength={MAX_NAME} sensitive error={shown('signerName')} testId="cl11-signer-name" />
        )}
        <TickBox checked={draft.agreed} onChange={(agreed) => { set({ agreed, agreedAt: agreed ? new Date().toISOString() : null }); }} id="cl11-agree" testId="cl11-agree" error={shown('agree')}>
          {draft.forMinor ? t('cl11.agreeGuardian') : t('cl11.agree')}
        </TickBox>
        <SignaturePad
          strokes={draft.strokes}
          onStrokes={(strokes) => { set({ strokes }); }}
          typed={draft.typedSignature}
          onTyped={(typedSignature) => { set({ typedSignature }); }}
          name={draft.signerName}
          error={shown('signature')}
        />
      </div>
      <StatusLine tone="success" icon="lock" testId="cl11-sealed">
        {t('cl11.sealed', { name })}
      </StatusLine>
      {problem}
    </Screen>
  );
}
