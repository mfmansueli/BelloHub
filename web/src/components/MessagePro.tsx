// "Message <Name>" (D62-1): every way out of these pages that goes to the professional. With her published "WhatsApp
// for clients" number it is a wa.me link with a short text ready in the page language (no API, no company: the client
// taps send in her own WhatsApp). Without a number the page never shows a dead button or an inert row: it says calmly
// that she has no number here yet, so the client knows to use whatever way she usually reaches her.

import type { JSX } from 'preact';

import { useT } from '../i18n';
import { ExternalLink, type ButtonVariant } from './Button';
import { Notice } from './Feedback';

interface MessageProps {
  /** `whatsAppUrl(...)`: null when she published no number. */
  readonly url: string | null;
  /** Her first name, as every other line on the page says it. */
  readonly name: string;
  readonly variant?: ButtonVariant;
  readonly testId?: string;
}

/** The WhatsApp button, or nothing. For a bar, where the calm line goes in the page body instead. */
export function MessageButton({ url, name, variant = 'primary', testId = 'message-pro' }: MessageProps): JSX.Element | null {
  const t = useT();
  if (url === null) return null;
  return (
    <ExternalLink href={url} variant={variant} testId={testId}>
      {t('bk1.messageWa', { name })}
    </ExternalLink>
  );
}

/** The calm line shown where the WhatsApp button would be when she has no number on her page. */
export function NoMessageNumber({ name, testId = 'no-number' }: { readonly name: string; readonly testId?: string }): JSX.Element {
  const t = useT();
  return (
    <Notice kind="quiet" icon="info" testId={testId}>
      {t('common.noMessageNumber', { name })}
    </Notice>
  );
}

/** The button when there is a number, the calm line when there is none: never nothing. */
export function MessagePro(props: MessageProps): JSX.Element {
  return props.url === null ? <NoMessageNumber name={props.name} /> : <MessageButton {...props} />;
}
