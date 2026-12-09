// F3 and D223 (W7, W7-assinar, W7-selfie, W7-feito), a consent by link: ONE page that scrolls only to read and
// choose. The client reads her professional's text exactly as she wrote it, says who will be seen (herself, or someone
// under 18: then she signs as the guardian, D17), writes her full name and ticks "I have read and agree" (unticked at
// the start). The signature is a row, "Signature and selfie": it opens the signature's own screen (SignatureScreen,
// never inside the scroll), and when the consent asks for a selfie, "Done" goes straight on to the front camera. She
// comes back to the page with both thumbnails, each with its own "Redo" (redoing one never clears the other).
//
// "Sign" stays dimmed until everything is there, and one line under it says what is missing. A press on the dimmed
// button shows each field's own message and takes her to the first one. "Sign" hands everything to the page that
// seals it (`onSign`); nothing here stores or sends anything, and nothing she typed or drew leaves the component.

import type { ComponentChildren, JSX } from 'preact';
import { useEffect, useState } from 'preact/hooks';

import type { LinkVisit, ProfessionalLite, PublicConsent } from '../../../api/types';
import { useFormatter } from '../../../app/context';
import { Button } from '../../../components/Button';
import { Segmented } from '../../../components/Choices';
import { StatusLine } from '../../../components/Feedback';
import { TextField } from '../../../components/Field';
import { Icon } from '../../../components/Icon';
import { LanguageSelect } from '../../../components/LanguageSelect';
import { ProHeader, Screen, Title, useDocumentTitle } from '../../../components/Layout';
import { TickBox } from '../../../components/TickBox';
import { useI18n } from '../../../i18n';
import type { ConsentState } from '../payload';
import { focusFirstInvalid } from '../../../lib/focusInvalid';
import { OfflineLine } from '../OfflineLine';
import { VisitLine } from '../VisitLine';
import { useStepFocus } from '../useStepFocus';
import { ConsentDocumentPages } from './ConsentDocumentPages';
import { EMPTY_CONSENT, MAX_NAME, afterSignature, consentProblems, hasConsentDraft, hasSignature, signedConsent, togglingInitial, type ConsentProblem } from './consentRules';
import { SelfieCamera } from './SelfieCamera';
import { signaturePng, typedSignaturePng } from './signatureImage';
import { SignatureScreen, SignatureThumb } from './SignatureScreen';
import type { ConsentDraft, ConsentStep, GuardianRelation } from './types';

interface Props {
  readonly professional: ProfessionalLite;
  readonly consent: PublicConsent;
  /** D227: one page of her document, a JPEG as base64 (the link's `getConsentPage`). */
  readonly loadPage?: (page: number) => Promise<string>;
  /** The visit the link was sent for (plan D1). */
  readonly visit?: LinkVisit | undefined;
  /** The step shown and the ways to another: the browser's history holds them (formHistory). */
  readonly step: ConsentStep;
  readonly onStep: (step: ConsentStep) => void;
  /** Shows a step in place of this one (the signature's "Done" opening the selfie): Back then skips the signature. */
  readonly onReplace: (step: ConsentStep) => void;
  /** The page is sealing and sending what she signed. */
  readonly busy: boolean;
  /** The sending page's own notice when the send failed (try again, the key, the link ended). */
  readonly problem?: ComponentChildren;
  /** A line above the title: what came before (G7: "Your health form was sent"). */
  readonly lead?: ComponentChildren;
  /** The first page of a consent link offers her languages at the top (W1); the booking's consent step does not. */
  readonly languages?: boolean;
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
  initials: 'cl11.missing.initials',
  relation: 'cl11.err.relation',
  signerName: 'cl11.err.name',
  agree: 'cl11.err.agree',
  signature: 'cl11.err.signature',
  selfie: 'cl11.err.selfie',
};
/** The words of each missing thing in the one-line hint ("Still needed: your full name and the signature."). */
const MISSING_KEYS: Readonly<Record<ConsentProblem, string>> = {
  initials: 'cl11.missing.initials',
  relation: 'cl11.missing.relation',
  signerName: 'cl11.missing.name',
  agree: 'cl11.missing.agree',
  signature: 'cl11.missing.signature',
  selfie: 'cl11.missing.selfie',
};

export function ConsentPage({ professional, consent, loadPage, visit, step, onStep, onReplace, busy, problem, lead, languages = false, onSign, onDraft }: Props): JSX.Element {
  const { t } = useI18n();
  const format = useFormatter();
  const [draft, setDraft] = useState<ConsentDraft>(EMPTY_CONSENT);
  const [tried, setTried] = useState(false);
  const name = professional.firstName;
  useStepFocus(`consent-${step}`);
  useDocumentTitle(step === 'page' ? consent.title : null);
  const drafted = hasConsentDraft(draft);
  useEffect(() => {
    onDraft?.(drafted);
  }, [drafted, onDraft]);

  const set = (change: Partial<ConsentDraft>): void => {
    setDraft((current) => ({ ...current, ...change }));
  };
  const problems = consentProblems(draft, consent);
  const shown = (which: ConsentProblem): string | undefined => (tried && problems.includes(which) ? t(PROBLEM_KEYS[which]) : undefined);

  const sign = (): void => {
    const png = draft.typedSignature ? typedSignaturePng(draft.signerName) : signaturePng(draft.strokes);
    const signed = signedConsent(draft, consent, png);
    if (signed !== null) onSign(signed);
  };

  const top = (
    <header class="topbar">
      <ProHeader professional={professional} />
      {languages ? <LanguageSelect offered={professional.locales} /> : null}
    </header>
  );

  if (step === 'sign') {
    return (
      <SignatureScreen
        value={{ strokes: draft.strokes, typed: draft.typedSignature }}
        name={draft.signerName}
        onCancel={() => {
          onStep('page');
        }}
        onDone={(value) => {
          const next = { ...draft, strokes: value.strokes, typedSignature: value.typed };
          setDraft(next);
          const to = afterSignature(next, consent);
          if (to === 'selfie') onReplace('selfie');
          else onStep('page');
        }}
      />
    );
  }

  if (step === 'selfie') {
    return (
      <Screen
        top={top}
        bar={
          <Button
            variant="tertiary"
            onClick={() => {
              onStep('page');
            }}
            testId="cl11-back"
          >
            {t('common.back')}
          </Button>
        }
      >
        <div>
          <Title>{t('cl11.selfie.title')}</Title>
        </div>
        <SelfieCamera
          onPhoto={(selfie) => {
            set({ selfie });
            onStep('page');
          }}
          name={name}
          forMinor={draft.forMinor}
        />
      </Screen>
    );
  }

  const missing = problems.length === 0 ? null : t('cl11.missing', { list: format.list(problems.map((which) => t(MISSING_KEYS[which]))) });
  const signedNow = hasSignature(draft);
  const signatureError = shown('signature');
  const selfieError = signedNow ? shown('selfie') : undefined;

  return (
    <Screen
      top={top}
      bar={
        <>
          <Button
            busy={busy}
            disabled={missing !== null}
            onDisabledPress={() => {
              setTried(true);
              focusFirstInvalid();
            }}
            onClick={sign}
            describedBy={missing === null ? undefined : 'cl11-missing'}
            testId="cl11-sign"
          >
            {t('cl11.sign')}
          </Button>
          {missing === null ? null : (
            <p class="bar-note" id="cl11-missing" data-testid="cl11-missing">
              {missing}
            </p>
          )}
        </>
      }
    >
      <OfflineLine />
      {lead}
      <div>
        <p class="eyebrow" data-testid="cl11-version">
          {t('cl11.version', { version: consent.version })}
        </p>
        <Title>
          <bdi dir="auto">{consent.title}</bdi>
        </Title>
      </div>
      <VisitLine startsAt={visit?.startsAt} timeZone={visit?.timeZone} />
      {consent.text === '' ? null : (
        <section class="card consent-text" aria-label={t('cl11.text.label', { name })} data-testid="cl11-text">
          {/* Her words, exactly as she wrote them: line breaks kept, her language's direction. */}
          <p dir="auto">{consent.text}</p>
        </section>
      )}
      {consent.document === undefined || loadPage === undefined ? null : (
        <section aria-label={t('cl11.text.label', { name })}>
          <ConsentDocumentPages
            document={consent.document}
            asksInitials={consent.asksInitials === true}
            initials={draft.initials}
            onInitial={(page) => {
              setDraft((current) => togglingInitial(current, page, new Date()));
            }}
            showMissing={tried && problems.includes('initials')}
            loadPage={loadPage}
          />
        </section>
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
        <TickBox
          checked={draft.agreed}
          onChange={(agreed) => {
            set({ agreed, agreedAt: agreed ? new Date().toISOString() : null });
          }}
          id="cl11-agree"
          testId="cl11-agree"
          error={shown('agree')}
        >
          {draft.forMinor ? t('cl11.agreeGuardian') : t('cl11.agree')}
        </TickBox>
        {consent.imageUse === undefined ? null : (
          // D227: a separate tick in her professional's own words; signing without it is allowed.
          <TickBox
            checked={draft.imageUse}
            onChange={(imageUse) => {
              set({ imageUse });
            }}
            id="cl11-image-use"
            testId="cl11-image-use"
          >
            <bdi dir="auto">{consent.imageUse}</bdi> <span class="meta">({t('common.optional')})</span>
          </TickBox>
        )}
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
        {signedNow ? (
          <div class="card card-flush list" data-testid="cl11-signed-rows">
            <div class="list-row sign-row">
              <SignatureThumb value={{ strokes: draft.strokes, typed: draft.typedSignature }} name={draft.signerName} />
              <div class="grow">
                <span class="strong">{t('cl11.sign.row')}</span>
                <span class="meta">{t('cl11.sign.ready')}</span>
              </div>
              <Button variant="link" onClick={() => { onStep('sign'); }} testId="cl11-signature-redo">
                {t('cl11.redo')}
                <span class="sr-only"> {t('cl11.sign.row')}</span>
              </Button>
            </div>
            {consent.asksSelfie ? (
              draft.selfie === null ? (
                <button type="button" class="list-row sign-row row-button" aria-invalid={selfieError === undefined ? undefined : 'true'} aria-describedby={selfieError === undefined ? undefined : 'cl11-selfie-error'} onClick={() => { onStep('selfie'); }} data-testid="cl11-selfie-row">
                  <span class="sign-row-icon" aria-hidden="true">
                    <Icon name="camera" />
                  </span>
                  <span class="grow">
                    <span class="strong">{t('cl11.selfie.row')}</span>
                    <span class="meta">{t('cl11.selfie.start')}</span>
                  </span>
                  <Icon name="chevron" />
                </button>
              ) : (
                <div class="list-row sign-row">
                  <img class="sign-row-photo" src={`data:image/jpeg;base64,${draft.selfie}`} alt={t('cl11.selfie.alt')} data-testid="cl11-selfie-image" />
                  <div class="grow">
                    <span class="strong">{t('cl11.selfie.row')}</span>
                    <span class="meta">{t('cl11.selfie.ready')}</span>
                  </div>
                  <Button variant="link" onClick={() => { onStep('selfie'); }} testId="cl11-selfie-redo">
                    {t('cl11.redo')}
                    <span class="sr-only"> {t('cl11.selfie.row')}</span>
                  </Button>
                </div>
              )
            ) : null}
          </div>
        ) : (
          <button
            type="button"
            id="cl11-signature-row"
            class="card list-row sign-row row-button"
            aria-invalid={signatureError === undefined ? undefined : 'true'}
            aria-describedby={signatureError === undefined ? undefined : 'cl11-signature-row-error'}
            onClick={() => {
              onStep('sign');
            }}
            data-testid="cl11-signature-row"
          >
            <span class="sign-row-icon" aria-hidden="true">
              <Icon name="sign" />
            </span>
            <span class="grow">
              <span class="strong">{consent.asksSelfie ? t('cl11.sign.rowSelfie') : t('cl11.sign.row')}</span>
              <span class="meta">{t('cl11.sign.rowHint')}</span>
            </span>
            <Icon name="chevron" />
          </button>
        )}
        {signatureError === undefined ? null : (
          <p class="field-error" id="cl11-signature-row-error" role="alert" data-testid="cl11-signature-error">
            <Icon name="alert" />
            <span>{signatureError}</span>
          </p>
        )}
        {selfieError === undefined ? null : (
          <p class="field-error" id="cl11-selfie-error" role="alert" data-testid="cl11-selfie-error">
            <Icon name="alert" />
            <span>{selfieError}</span>
          </p>
        )}
      </div>
      <StatusLine tone="success" icon="lock" testId="cl11-sealed">
        {t('cl11.sealed', { name })}
      </StatusLine>
      {problem}
    </Screen>
  );
}
