//
//  ClientDeleteDataRow.swift
//  BelloHub
//

import SwiftUI

/// "Delete data" at the end of 4.3 ClientEdit (D30, product rule 8): when a client asks to be forgotten, everything of
/// hers leaves this iPhone at once and the booking server is told to forget her too (queued, so it reaches the server
/// even if the phone is offline now). Its own file because it owns its confirmation, progress and error. The
/// confirmation names the appointments still to come, which go with the rest without a word to the client (CLI-12).
struct ClientDeleteDataRow: View {
    let clientID: UUID
    /// Her first name, for the confirmation ("Delete the data of Ana?").
    let firstName: String
    /// Its own identifier where several can show (the data requests in Alerts); the edit screen keeps its own.
    var identifier = "clientEdit.deleteDataRow"
    /// Called with the ids of the queued server deletions (D74: a data request waits for them).
    let onDeleted: (_ serverActions: [UUID]) -> Void

    @State private var confirms = false
    @State private var failed = false
    /// Her appointments still to come, read when she taps the row.
    @State private var upcoming: [Appointment] = []
    @Environment(ClientDataDeletionService.self) private var deletion
    @Environment(ProfileService.self) private var profile
    @Environment(\.locale) private var locale

    var body: some View {
        ActionRow(
            icon: .trash, title: "clientEdit.deleteData.title", subtitle: Text("clientEdit.deleteData.subtitle"),
            tone: .coral, showsChevron: false, identifier: identifier, action: ask
        )
        .disabled(deletion.isDeleting)
        .confirmationDialog(dialogTitle, isPresented: $confirms, titleVisibility: .visible) {
            Button(role: .destructive, action: delete) { Text("clientEdit.deleteData.confirm") }
                .accessibilityIdentifier("clientEdit.deleteDataConfirmButton")
            Button(role: .cancel) {} label: { Text("common.cancel") }
        } message: {
            Text(dialogMessage)
        }
        .alert(Text("clientEdit.deleteData.error"), isPresented: $failed) {
            Button(role: .cancel) {} label: { Text("common.close") }
        }
    }

    private var dialogTitle: Text {
        Text(LocalizedStringResource(
            "clientEdit.deleteData.dialogTitle", defaultValue: "Delete the data of \(BidiIsolate.wrap(firstName))?"
        ).localized(in: locale))
    }

    /// What goes, and, when there are appointments to come, how many, the next one and what cancelling first changes.
    private var dialogMessage: String {
        let base = String(
            localized: LocalizedStringResource("clientEdit.deleteData.dialogMessage").localized(in: locale)
        )
        guard let next = upcoming.first else { return base }
        let name = BidiIsolate.wrap(firstName)
        let day = formatters.dayAndTime(
            next.startsAt, now: Date(),
            today: LocalizedStringResource("clientProfile.today").resolved(in: locale),
            tomorrow: LocalizedStringResource("clientProfile.tomorrow").resolved(in: locale)
        )
        let count = upcoming.count
        let notice = String(localized: LocalizedStringResource(
            "clientEdit.deleteData.upcoming",
            defaultValue: """
            Upcoming appointments: \(count) (next: \(day)). They are deleted too, without telling \(name). \
            To let \(name) know, cancel them first.
            """
        ).localized(in: locale))
        return "\(notice)\n\n\(base)"
    }

    private var formatters: Formatters {
        let timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: timeZone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }

    private func ask() {
        Task {
            upcoming = ClientDeletionNotice.upcoming(await deletion.appointments(of: clientID), now: Date())
            confirms = true
        }
    }

    private func delete() {
        Task {
            do {
                let serverActions = try await deletion.deleteClientData(clientID: clientID)
                onDeleted(serverActions)
            } catch {
                failed = true
            }
        }
    }
}
