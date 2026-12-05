// F3, the authorization before photos and files are sent (photos canvas, items 2 and 5): unticked at the start, and
// without it nothing is sent. It says who keeps them (her professional, on her iPhone), that Bello Hub cannot open them,
// and links to how they are protected. The page keeps the proof that goes with the answer: when she ticked it and which
// version of the words she read.

import type { JSX } from 'preact';

import { ExternalLink } from '../../../components/Button';
import { TickBox } from '../../../components/TickBox';
import { useT } from '../../../i18n';

/** The version of the authorization words. Changing the words (in any language) makes the next version. */
export const AUTHORIZATION_TEXT_VERSION = 1;

/** The proof kept with the answer: when she ticked the box, and which words she read. */
export interface Authorization {
  readonly at: string;
  readonly textVersion: number;
}

export function authorizationOf(now: Date): Authorization {
  return { at: now.toISOString(), textVersion: AUTHORIZATION_TEXT_VERSION };
}

interface Props {
  /** Her professional's first name, who keeps the photos and files. */
  readonly name: string;
  readonly checked: boolean;
  readonly onChange: (checked: boolean) => void;
  /** "Send" was pressed with the box empty. */
  readonly showError: boolean;
}

export function AuthorizationBox({ name, checked, onChange, showError }: Props): JSX.Element {
  const t = useT();
  return (
    <section class="card stack-sm" aria-label={t('cl10.req.auth.label')} data-testid="req-auth">
      <TickBox checked={checked} onChange={onChange} id="req-auth-box" testId="req-auth-box" error={showError && !checked ? t('cl10.req.auth.err') : undefined}>
        {t('cl10.req.auth.text', { name })}
      </TickBox>
      {/* A new tab: the form and what she chose stay as they are in this one. */}
      <ExternalLink href="/privacy" class="link-button" testId="req-auth-how">
        {t('cl10.req.auth.how')}
      </ExternalLink>
    </section>
  );
}
