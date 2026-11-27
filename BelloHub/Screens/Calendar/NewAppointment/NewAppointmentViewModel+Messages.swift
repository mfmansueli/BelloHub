//
//  NewAppointmentViewModel+Messages.swift
//  BelloHub
//

import Foundation

extension NewAppointmentViewModel {
    static var unavailableMessage: String {
        String(interface: LocalizedStringResource(
            "newAppointment.error.load",
            defaultValue: "We could not read your clients and services. Check that your iPhone is unlocked."
        ))
    }
}

// MARK: - Confirmation Message

extension NewAppointmentViewModel {
    /// Builds the confirmation message for the booked appointment, including client name, service, date, time,
    /// full address and booking link.
    func confirmationMessageText(formatters: Formatters) -> String {
        guard let client = selectedClient, let service = selectedService, let start else { return "" }
        let localization = profileService.profile.flatMap { AppLocalization(rawValue: $0.appLocaleID) } ?? .en
        let confirmReply = bookingSetup.quickReplies.first { $0.builtInKey == BuiltInQuickReply.confirm.rawValue }
        // The public booking page would invite this client to book a second visit while registration is pending.
        let link = exclusiveManageLink
        let location = bookingSetup.setup.location
        let profile = profileService.profile
        let businessName = profile?.businessName.trimmingCharacters(in: .whitespacesAndNewlines)
        let businessDisplay = (businessName?.isEmpty == false ? businessName : profile?.displayName) ?? ""
        let input = BookingConfirmationText.Input(
            client: client, serviceName: service.name, startsAt: start, link: link,
            location: location, businessName: businessDisplay, confirmReply: confirmReply,
            localization: localization, formatters: formatters
        )
        return BookingConfirmationText.text(for: input)
    }

    /// Opens WhatsApp with the confirmation message ready to send to the client.
    func sendConfirmationWhatsApp(messageText: String) async {
        await sendConfirmation(messageText: messageText, preferred: .whatsapp)
    }

    /// Opens Messages (SMS / iMessage) with the confirmation message ready to send to the client.
    func sendConfirmationSMS(messageText: String) async {
        await sendConfirmation(messageText: messageText, preferred: .messages)
    }

    /// W08: the line under the message says the chat opened; VoiceOver hears it. A client gone since (deleted on
    /// another screen) used to do nothing.
    private func sendConfirmation(messageText: String, preferred: MessagingChannel) async {
        guard let client = selectedClient else {
            toasts.show(AgendaToast.chatFailed, kind: .problem)
            return
        }
        confirmationOutcome = await messages.send(
            text: messageText, to: client.id, phoneE164: client.phoneE164,
            template: BuiltInQuickReply.confirm.rawValue, preferred: preferred, now: now()
        )
        if case .opened? = confirmationOutcome { toasts.announce(AgendaToast.chatOpened, haptic: true) }
    }
}
