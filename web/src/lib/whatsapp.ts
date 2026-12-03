// "Message <Name>": a wa.me link with the text ready. The page opens it; the client taps send (D14, D31).

import { isCanonicalPhone } from './phone/shape';

/** Whether her number can be a link at all: without one, no screen may offer WhatsApp. */
export function hasWhatsApp(e164: string | undefined): e164 is string {
  return e164 !== undefined && isCanonicalPhone(e164);
}

/** Null for a number that is not stored as it must be: cleaning it could open another person's chat. */
export function whatsAppUrl(e164: string | undefined, text: string): string | null {
  return hasWhatsApp(e164) ? `https://wa.me/${e164.slice(1)}?text=${encodeURIComponent(text)}` : null;
}
