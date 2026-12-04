//
//  EmptyStateSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// `EmptyState` in every snapshot cell (`ComponentSnapshot`), with the app's longest words: the Clients list's
/// three ways to start (a card of rows) named after the longest client term, the longest message of any empty list,
/// and the neutral day off.
@MainActor
@Suite("EmptyState snapshots")
struct EmptyStateSnapshotTests {
    @Test("Every empty state fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("EmptyState")
            .state("clients, three choices") { context in clients(context) }
            .state("longest message, one action") { context in
                EmptyState(
                    icon: .lock,
                    title: Text(verbatim: context.string("blockList.empty.title")),
                    message: Text(verbatim: context.string("followUps.empty.message")),
                    actions: [.primary(Text(verbatim: context.string("calendar.toolbar.blockTime")), id: "block") {}]
                )
            }
            .state("day off, neutral") { context in
                EmptyState(
                    icon: .moon,
                    title: Text(verbatim: context.string("calendar.dayOff.title")),
                    message: Text(verbatim: context.string("calendar.dayOff.message")),
                    artwork: .neutral,
                    actions: [
                        .secondary(Text(verbatim: context.string("calendar.dayOff.bookAnyway")), id: "book") {},
                        .tertiary(Text(verbatim: context.string("calendar.dayOff.changeHours")), id: "hours") {}
                    ]
                )
            }
            .sweep()
    }

    /// The empty Clients list: Import, Add and the booking link as one card, then the line about the contacts.
    @ViewBuilder
    private func clients(_ context: SnapshotContext) -> some View {
        let plural = BidiIsolate.wrap(ClientTerm.patient.plural.resolved(in: context.locale))
        let singular = BidiIsolate.wrap(ClientTerm.patient.singular.resolved(in: context.locale))
        EmptyState(
            icon: .clients,
            title: Text(verbatim: context.string(LocalizedStringResource(
                "clients.empty.title", defaultValue: "No \(plural) yet"
            ))),
            message: Text(verbatim: context.string("clients.empty.choose")),
            actions: [
                .choice(
                    Text(verbatim: context.string(LocalizedStringResource(
                        "clients.importClients", defaultValue: "Import \(plural)"
                    ))),
                    subtitle: Text(verbatim: context.string("clients.empty.import.subtitle")),
                    icon: .download, area: .clients,
                    badge: Text(verbatim: context.string("clients.empty.import.badge")), id: "import"
                ) {},
                .choice(
                    Text(verbatim: context.string(LocalizedStringResource(
                        "clients.addClient", defaultValue: "Add \(singular)"
                    ))),
                    subtitle: Text(verbatim: context.string("clients.empty.add.subtitle")),
                    icon: .userPlus, area: .clients, id: "add"
                ) {},
                .choice(
                    Text(verbatim: context.string("clients.empty.shareLink")),
                    subtitle: Text(verbatim: context.string("clients.empty.share.subtitle")),
                    icon: .link, area: .agenda, id: "share", share: ""
                )
            ],
            footnote: Text(verbatim: context.string("clients.empty.footnote"))
        )
    }
}
