import type { Deps } from '../app/Deps.js';
import type { BookingDoc } from './docs.js';
import { spendBookingEmail } from './emailBudget.js';
import { emailHashOf } from './emailProof.js';
import { plainText } from './emailText.js';
import type { EmailTemplateId } from '../messaging/emailTemplates.js';
import { formatWhen } from '../messaging/render.js';
import { loadLocation, shownLocation } from './location.js';
import { profileFor } from './movedSlug.js';
import { ms, plainReader } from './store.js';

/** The e-mails about a visit that is (or may become) hers, which say where she works when the client may see it. */
const PLACE_TEMPLATES: ReadonlySet<EmailTemplateId> = new Set([
  'bookingConfirmed',
  'bookingPending',
  'bookingApproved',
  'bookingMoved',
  'bookingRestored',
  'bookingUpdated',
  'bookingReminder',
  'clientMoved'
]);

export interface BookingEmailInput {
  template: EmailTemplateId;
  booking: BookingDoc;
  professionalName: string;
  /** The raw manage token, when this call just made it. The server cannot recover it later. */
  manageToken?: string | undefined;
  /** Use the professional's page instead of the manage link (declined, cancelled by her). Ignored without a token. */
  linkToPage?: boolean;
  /** Use the Book again page of the manage link (she canceled it herself): no "Change or cancel" button. */
  linkToRebook?: boolean;
}

/**
 * The booking email, best effort: a booking never fails because an email could not be sent (D31). It carries booking
 * facts and a link only. Returns whether an email went out.
 */
export async function sendBookingEmail(deps: Deps, input: BookingEmailInput): Promise<boolean> {
  const { booking } = input;
  const to = booking.client.email;
  if (!to || !deps.messenger.emailAvailable) return false;
  if (!(await spendBookingEmail(deps, { ownerUid: booking.ownerUid, emailHash: booking.emailHash ?? emailHashOf(deps.pepper, to) }))) return false;
  const base = deps.settings.webBaseUrl;
  const hasToken = !input.linkToPage && input.manageToken !== undefined;
  const toManage = hasToken && !input.linkToRebook;
  const link = hasToken
    ? `${base}/m/${input.manageToken}${input.linkToRebook ? '/rebook' : ''}`
    : `${base}/${booking.slug}`;
  try {
    // Where she works, by the one visibility rule (lib/location.ts): a request still waiting for her shows it only
    // when she put it on her page.
    const placed = PLACE_TEMPLATES.has(input.template);
    const place = placed
      ? shownLocation(await loadLocation(deps.db, booking.ownerUid).catch(() => undefined), booking)
      : undefined;
    // D116: a home visit says instead that she will message the client for the address (on WhatsApp when her page
    // has a number). Read only for home visits, so a studio booking costs no extra read.
    const homeVisit =
      placed && booking.atClientHome
        ? { onWhatsApp: Boolean((await profileFor(plainReader, deps.db, booking.slug).catch(() => undefined))?.whatsappE164) }
        : undefined;
    await deps.messenger.sendEmail({
      template: input.template,
      to,
      locale: booking.client.locale,
      vars: {
        // SEC-01: her free text never becomes a link in a mail from our domain.
        professional: plainText(input.professionalName),
        service: plainText(booking.serviceName),
        when: formatWhen(ms(booking.startsAt), booking.timeZoneID, booking.client.locale),
        link
      },
      place,
      homeVisit,
      manageLink: toManage ? link : undefined
    });
    deps.log.info('email.sent', { template: input.template });
    return true;
  } catch {
    deps.log.warn('email.failed', { template: input.template });
    return false;
  }
}

/**
 * JOURNEY-17: the e-mail after the client changed her own visit on her page (moved, canceled, asked to move), so the
 * last e-mail she holds never shows an old time. The link is the personal link she just used (no new one is minted).
 */
export async function sendClientChangeEmail(
  deps: Deps,
  template: 'clientMoved' | 'clientCancelled' | 'clientAskedMove',
  booking: BookingDoc,
  manageToken: string
): Promise<boolean> {
  let professionalName: string;
  try {
    professionalName = (await profileFor(plainReader, deps.db, booking.slug))?.displayName ?? '';
  } catch {
    return false;
  }
  // After her own cancel the link opens Book again on the same personal link, so the e-mail never offers "Change or
  // cancel" for a visit that is gone.
  return sendBookingEmail(deps, {
    template,
    booking,
    professionalName,
    manageToken,
    linkToRebook: template === 'clientCancelled'
  });
}
