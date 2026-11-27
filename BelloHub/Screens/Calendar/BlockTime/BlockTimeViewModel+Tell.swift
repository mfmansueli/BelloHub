//
//  BlockTimeViewModel+Tell.swift
//  BelloHub
//

import Foundation

extension BlockTimeViewModel {
    // MARK: - Telling the clients

    /// The chat can open: the screen was given her messages and business.
    var canTell: Bool { messages != nil && business != nil }

    func tell(_ visit: Appointment) {
        Task { await tellAsync(visit) }
    }

    /// Opens the chat of one cancelled client with the cancellation message ready (the same text as 3.5 Cancel); she
    /// reads it and presses send.
    func tellAsync(_ visit: Appointment) async {
        guard let messages, let business, let client = clients[visit.clientID] else {
            // W05: the client is gone (deleted, merged): say it instead of doing nothing.
            toasts.show(AgendaToast.chatFailed, kind: .problem)
            return
        }
        let link = bookingSetup.setup.slug.map { BookingLink(slug: $0).messageText }
        let text = AppointmentMessageComposer.text(
            for: .cancelled,
            values: AppointmentMessageComposer.values(client: client, appointment: visit, link: link),
            localization: business.localization, formatters: business.messageFormatters
        )
        let outcome = await messages.send(
            text: text, to: client.id, phoneE164: client.phoneE164,
            template: AppointmentMessageKind.cancelled.logTemplate, preferred: business.preferredChannel, now: now()
        )
        // W05: "Opened" only when a chat app opened; the share card is not a chat yet (it was a false success).
        switch outcome {
        case .opened:
            opened.insert(visit.id)
            share = nil
            toasts.announce(AgendaToast.chatOpened, haptic: true)
        case .needsShareSheet(let shared):
            share = SharePayload(text: shared)
        }
    }
}
