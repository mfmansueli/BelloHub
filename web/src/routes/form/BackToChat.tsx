// F3, "Back to the chat with Maria" (refino canvas item 6, plan D2): after Send, the way back to where the link came
// from, her professional's WhatsApp chat (D179: anything sent to one client opens that client's chat). Without a number
// she can be messaged on, it does not show: the page then simply says it can be closed.

import type { JSX } from 'preact';

import type { ProfessionalLite } from '../../api/types';
import { ExternalLink } from '../../components/Button';
import { Icon } from '../../components/Icon';
import { useT } from '../../i18n';
import { whatsAppUrl } from '../../lib/whatsapp';

export function BackToChat({ professional }: { professional: ProfessionalLite }): JSX.Element | null {
  const t = useT();
  // No text: the chat opens as she left it.
  const url = whatsAppUrl(professional.whatsappE164, '');
  if (url === null) return null;
  return (
    <ExternalLink href={url} variant="secondary" testId="cl10-back-to-chat">
      <Icon name="chat" />
      {t('cl10.backToChat', { name: professional.firstName })}
    </ExternalLink>
  );
}
