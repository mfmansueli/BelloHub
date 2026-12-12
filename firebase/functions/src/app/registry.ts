// Every callable use case, in one list. `index.ts` exports each as a deployed function; the contract tests check this
// list against API.md and against the exports, so a function cannot exist without being documented (and vice versa).

import { acknowledgeMailboxItem } from '../owner/acknowledgeMailboxItem.js';
import { cancelBookingByOwner } from '../owner/cancelBookingByOwner.js';
import { claimSlug } from '../owner/claimSlug.js';
import { cancelFormLink } from '../owner/cancelFormLink.js';
import { getFormLinkOpens } from '../owner/getFormLinkOpens.js';
import { closeBookingByOwner } from '../owner/closeBookingByOwner.js';
import { createFormLink } from '../owner/createFormLink.js';
import { createPagePreview } from '../owner/createPagePreview.js';
import { putConsentPages } from '../owner/putConsentPages.js';
import { deleteAccount } from '../owner/deleteAccount.js';
import { previewAccountDeletion } from '../owner/previewAccountDeletion.js';
import { deleteClientServerData } from '../owner/deleteClientServerData.js';
import { ensureAccount } from '../owner/ensureAccount.js';
import { getMailboxItem } from '../owner/getMailboxItem.js';
import { isSlugAvailable } from '../owner/isSlugAvailable.js';
import { markClientConfirmed } from '../owner/markClientConfirmed.js';
import { markNoShow } from '../owner/markNoShow.js';
import { moveBookingByOwner } from '../owner/moveBookingByOwner.js';
import { offerWaitlistSlot } from '../owner/offerWaitlistSlot.js';
import { publishAvailability } from '../owner/publishAvailability.js';
import { publishPortal } from '../owner/publishPortal.js';
import { publishProfile } from '../owner/publishProfile.js';
import { registerDevice } from '../owner/registerDevice.js';
import { removeWaitlistEntry } from '../owner/removeWaitlistEntry.js';
import { reserveRegistration } from '../owner/reserveRegistration.js';
import { reserveRegistrations } from '../owner/reserveRegistrations.js';
import { respondBookingRequest } from '../owner/respondBookingRequest.js';
import { respondRescheduleRequest } from '../owner/respondRescheduleRequest.js';
import { restoreBookingByOwner } from '../owner/restoreBookingByOwner.js';
import { updateBookingByOwner } from '../owner/updateBookingByOwner.js';
import { setHoldNewClients } from '../owner/setHoldNewClients.js';
import { setNotificationPrefs } from '../owner/setNotificationPrefs.js';
import { setOnlineBookingStopped } from '../owner/setOnlineBookingStopped.js';
import { mintManageLink } from '../owner/mintManageLink.js';
import { registerManualBooking } from '../owner/registerManualBooking.js';
import { removeDevice } from '../owner/removeDevice.js';
import { answerKeyRequest } from '../owner/answerKeyRequest.js';
import { createKeyRequest } from '../owner/createKeyRequest.js';
import { getKeyRequest } from '../owner/getKeyRequest.js';
import { getKeyRequests } from '../owner/getKeyRequests.js';
import { joinKeyRequest } from '../owner/joinKeyRequest.js';
import { revealKeyRequest } from '../owner/revealKeyRequest.js';
import { setSeedFingerprint } from '../owner/setSeedFingerprint.js';
import { suggestBookingTime } from '../owner/suggestBookingTime.js';
import { syncPlan } from '../owner/syncPlan.js';
import { unregisterDevice } from '../owner/unregisterDevice.js';
import { updateInboxKey } from '../owner/updateInboxKey.js';
import { createBooking } from '../public/createBooking.js';
import { findBookings } from '../public/findBookings.js';
import { checkBookingGate } from '../public/checkBookingGate.js';
import { forgetDevice } from '../public/forgetDevice.js';
import { getFormContext } from '../public/getFormContext.js';
import { getFormLinkContext } from '../public/getFormLinkContext.js';
import { getConsentPage } from '../public/getConsentPage.js';
import { getHold } from '../public/getHold.js';
import { getPortal } from '../public/getPortal.js';
import { getPreviewPage } from '../public/getPreviewPage.js';
import { getPreviewSlots } from '../public/getPreviewSlots.js';
import { getPublicPage } from '../public/getPublicPage.js';
import { getSlots } from '../public/getSlots.js';
import { holdSlot } from '../public/holdSlot.js';
import { joinWaitlist } from '../public/joinWaitlist.js';
import { sendEmailCode } from '../public/sendEmailCode.js';
import { submitSealed } from '../public/submitSealed.js';
import { verifyEmailCode } from '../public/verifyEmailCode.js';
import { cancelBooking } from '../token/cancelBooking.js';
import { confirmPresence } from '../token/confirmPresence.js';
import { getBooking } from '../token/getBooking.js';
import { rebook } from '../token/rebook.js';
import { reportLate } from '../token/reportLate.js';
import { requestReschedule } from '../token/requestReschedule.js';
import { rescheduleBooking } from '../token/rescheduleBooking.js';
import type { AnyUseCase } from './UseCase.js';

export const USE_CASES: readonly AnyUseCase[] = [
  // public and token (the web booking app)
  getPublicPage, getSlots, holdSlot, getHold, sendEmailCode, verifyEmailCode, createBooking, findBookings, joinWaitlist,
  getBooking, confirmPresence, reportLate, cancelBooking, rescheduleBooking, requestReschedule, rebook,
  getFormContext, getFormLinkContext, getConsentPage, submitSealed, getPortal, forgetDevice, checkBookingGate,
  getPreviewPage, getPreviewSlots,
  // owner (the iPhone app)
  ensureAccount, reserveRegistration, reserveRegistrations, syncPlan, isSlugAvailable, claimSlug, publishProfile,
  publishAvailability, createPagePreview, updateInboxKey, respondBookingRequest, respondRescheduleRequest, cancelBookingByOwner,
  moveBookingByOwner, restoreBookingByOwner, updateBookingByOwner, closeBookingByOwner, markClientConfirmed, suggestBookingTime, mintManageLink, createFormLink, cancelFormLink, getFormLinkOpens, putConsentPages, registerManualBooking, offerWaitlistSlot, removeWaitlistEntry, markNoShow,
  setOnlineBookingStopped, setHoldNewClients, publishPortal,
  getMailboxItem, acknowledgeMailboxItem, registerDevice, unregisterDevice, removeDevice, setNotificationPrefs,
  createKeyRequest, getKeyRequests, getKeyRequest, joinKeyRequest, revealKeyRequest, answerKeyRequest, setSeedFingerprint, deleteClientServerData,
  previewAccountDeletion, deleteAccount
];

export const USE_CASE_NAMES: readonly string[] = USE_CASES.map((useCase) => useCase.name);

export function findUseCase(name: string): AnyUseCase | undefined {
  return USE_CASES.find((useCase) => useCase.name === name);
}
