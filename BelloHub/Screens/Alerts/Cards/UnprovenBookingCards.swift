//
//  UnprovenBookingCards.swift
//  BelloHub
//

import SwiftUI

/// D82 (SEC-05): "Is this {client}?" for a link booking whose phone is her client's number but was never proven (no
/// SMS, no proven link, no known address). The visit is in her calendar on that client; until she answers, nothing
/// from the booking is filed into the record by itself. Yes keeps it there; "No, somebody else" moves the visit to a
/// new client made from what was typed on the page.
struct UnprovenBookingCards: View {
    let questions: [UnprovenBookings.Question]
    let formatters: Formatters

    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    @Environment(\.locale) private var locale
    @State private var working: String?
    @State private var failed = false

    var body: some View {
        ForEach(questions) { card($0).motionRow() }
            .alert(Text("alerts.identity.error"), isPresented: $failed) {
                Button(role: .cancel) {} label: { Text("common.close") }
            }
    }

    private func card(_ question: UnprovenBookings.Question) -> some View {
        let client = BidiIsolate.wrap(question.clientName)
        return AlertCard(
            icon: .shield, tone: .peach,
            title: Text(spoken: LocalizedStringResource(
                "alerts.identity.title", defaultValue: "Is this \(client)?"
            ), locale: locale),
            message: Text(spoken: message(question), locale: locale),
            identifier: "alerts.identity.\(question.id)"
        ) {
            MailboxButtonPair {
                Button { inbox?.confirmIdentity(bookingID: question.id) } label: {
                    Text(LocalizedStringResource("alerts.identity.yes", defaultValue: "Yes, it's \(client)")
                        .localized(in: locale))
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("alerts.identity.\(question.id).yes")
            } trailing: {
                Button { keepApart(question.id) } label: { Text("alerts.identity.no") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("alerts.identity.\(question.id).no")
            }
            .disabled(working == question.id)
        }
    }

    private func message(_ question: UnprovenBookings.Question) -> String {
        let typed = BidiIsolate.wrap(question.typedName)
        let service = BidiIsolate.wrap(question.serviceName)
        let when = formatters.dateTime(question.startsAt)
        let client = BidiIsolate.wrap(question.clientName)
        return LocalizedStringResource(
            "alerts.identity.message",
            defaultValue: """
                \(typed) booked \(service), \(when), with the phone number of \(client) but didn't confirm the \
                number. Until you answer, nothing sent through this booking is filed in that record.
                """
        ).resolved(in: locale)
    }

    private func keepApart(_ bookingID: String) {
        guard let inbox, working == nil else { return }
        working = bookingID
        Task {
            defer { working = nil }
            do { try await inbox.keepApart(bookingID: bookingID) } catch { failed = true }
        }
    }
}
