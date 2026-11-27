//
//  RequestNextStepsRow.swift
//  BelloHub
//

import SwiftUI

/// Open visit and Message <name> under the outcome of a booking request (HOME-04, `RequestNextSteps`). A message
/// about the visit or to her client opens the app's message sheet; to a person she declined who is not her client, a
/// WhatsApp chat with the number of the request.
struct RequestNextStepsRow: View {
    let steps: RequestNextSteps
    let firstName: String
    @Binding var agendaSheet: AgendaSheet?

    @Environment(\.locale) private var locale
    @Environment(\.openURL) private var openURL
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        if !steps.isEmpty {
            FittingRow(fillsWidth: true) {
                if let visitID = steps.openVisitID {
                    NavigationLink(value: AgendaRoute.appointment(id: visitID)) {
                        Text("bookingRequest.next.openVisit")
                    }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("bookingRequest.next.openVisit")
                }
                if let message = steps.message {
                    Button { send(message) } label: { Text(messageTitle) }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("bookingRequest.next.message")
                }
            }
        }
    }

    private var messageTitle: LocalizedStringResource {
        let name = BidiIsolate.wrap(firstName)
        return LocalizedStringResource("messageClient.title", defaultValue: "Message \(name)").localized(in: locale)
    }

    private func send(_ message: RequestNextSteps.Message) {
        switch message {
        case .visit(let id): agendaSheet = .message(appointmentID: id)
        case .client(let id): agendaSheet = .clientMessage(ClientMessageRequest(clientID: id, kind: .general))
        case .whatsApp(let phone):
            // I07: no link, or WhatsApp did not open, used to do nothing.
            guard let url = MessageLinks.whatsApp(phoneE164: phone, text: "") else { return chatFailed() }
            openURL(url) { opened in if !opened { chatFailed() } }
        }
    }

    private func chatFailed() {
        toasts?.show(
            String(interface: LocalizedStringResource(
                "toast.inbox.chatFailed", defaultValue: "Couldn't open the chat"
            )),
            kind: .problem
        )
    }
}
