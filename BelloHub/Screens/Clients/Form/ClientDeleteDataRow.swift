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
    /// Off inside a grouped card (Edit client's last rows, CV-CL4).
    var standsAlone = true
    /// Called with the ids of the queued server deletions (D74: a data request waits for them).
    let onDeleted: (_ serverActions: [UUID]) -> Void

    @State private var confirms = false
    @State private var failed = false
    /// Her appointments still to come, read when she taps the row; nil when they could not be read.
    @State private var upcoming: [Appointment]? = []
    @Environment(ClientDataDeletionService.self) private var deletion
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(ProfileService.self) private var profile
    @Environment(\.locale) private var locale

    var body: some View {
        ActionRow(
            icon: .trash, area: .clients, title: "clientEdit.deleteData.title",
            subtitle: Text("clientEdit.deleteData.subtitle"), isDestructive: true,
            showsChevron: false, standsAlone: standsAlone, identifier: identifier, action: ask
        )
        // Everything of hers leaves the vault (photos included) before the toast: the row works until then.
        .buttonLoading(deletion.isDeleting)
        .anchoredConfirmation(dialogTitle, isPresented: $confirms) {
            Button(role: .destructive, action: delete) { Text("clientEdit.deleteData.confirm") }
                .accessibilityIdentifier("clientEdit.deleteDataConfirmButton")
            Button(role: .cancel) {} label: { Text("common.cancel") }
        } message: {
            dialogMessage
        }
        .alert(Text("clientEdit.deleteData.error"), isPresented: $failed) {
            Button(action: delete) { Text("clientProfile.error.retry") }
                .accessibilityIdentifier("clientEdit.deleteDataRetryButton")
            Button(role: .cancel) {} label: { Text("common.close") }
        } message: {
            Text("clientEdit.deleteData.errorMessage")
        }
    }

    /// The question, then, when there are appointments to come, how many, the next one and what cancelling first
    /// changes: in the title, because iOS draws a confirmation's message in a grey under 4.5:1 and she must read this
    /// before choosing (D365, FD-77).
    private var dialogTitle: Text {
        let question = String(localized: LocalizedStringResource(
            "clientEdit.deleteData.dialogTitle",
            defaultValue: "Delete the data of \(BidiIsolate.wrap(firstName)) for good?"
        ).localized(in: locale))
        guard let upcomingNotice else { return Text(verbatim: question) }
        return Text(verbatim: "\(question)\n\(upcomingNotice)")
    }

    /// What goes.
    private var dialogMessage: Text {
        Text(LocalizedStringResource("clientEdit.deleteData.dialogMessage").localized(in: locale))
    }

    /// The appointments still to come, or that they could not be checked; nil when there are none.
    private var upcomingNotice: String? {
        let name = BidiIsolate.wrap(firstName)
        guard let upcoming else {
            return String(localized: LocalizedStringResource(
                "clientEdit.deleteData.upcomingUnknown",
                defaultValue: """
                Booked appointments couldn't be checked. Any still to come are deleted too, without telling \(name).
                """
            ).localized(in: locale))
        }
        guard let next = upcoming.first else { return nil }
        let day = formatters.dayAndTime(
            next.startsAt, now: Date(),
            today: LocalizedStringResource("clientProfile.today").resolved(in: locale),
            tomorrow: LocalizedStringResource("clientProfile.tomorrow").resolved(in: locale)
        )
        let count = upcoming.count
        return String(localized: LocalizedStringResource(
            "clientEdit.deleteData.upcoming",
            defaultValue: """
            Upcoming appointments: \(count) (next: \(day)). They are deleted too, without telling \(name). \
            To let \(name) know, cancel them first.
            """
        ).localized(in: locale))
    }

    private var formatters: Formatters {
        let timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: timeZone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }

    private func ask() {
        Task {
            upcoming = await deletion.appointments(of: clientID).map { ClientDeletionNotice.upcoming($0, now: Date()) }
            confirms = true
        }
    }

    private func delete() {
        Task {
            do {
                let serverActions = try await deletion.deleteClientData(clientID: clientID)
                // The screen she lands on no longer has the client: the toast says what went (never Undo, D30).
                toasts?.show(ClientFormFeedback.afterDeletion(
                    serverActions: serverActions.count, networkWaits: deletion.waitsForNetwork
                ))
                onDeleted(serverActions)
            } catch {
                failed = true
            }
        }
    }
}
