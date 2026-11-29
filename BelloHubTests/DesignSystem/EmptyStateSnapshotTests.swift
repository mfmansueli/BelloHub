//
//  EmptyStateSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// `EmptyState` in every snapshot cell (`ComponentSnapshot`), with the app's longest words: the Clients list's three
/// actions named after the longest client term, the longest message of any empty list, and the neutral day off.
@MainActor
@Suite("EmptyState snapshots")
struct EmptyStateSnapshotTests {
    @Test("Every empty state fits in every language, theme, text size and width")
    func sweep() async throws {
        let url = try #require(URL(string: "https://bellohub.app/b/ana-costa-estetica"))
        await ComponentSnapshot("EmptyState")
            .state("clients, three actions") { context in
                let plural = BidiIsolate.wrap(ClientTerm.patient.plural.resolved(in: context.locale))
                let singular = BidiIsolate.wrap(ClientTerm.patient.singular.resolved(in: context.locale))
                EmptyState(
                    icon: .clients,
                    title: Text(verbatim: context.string(LocalizedStringResource(
                        "clients.empty.title", defaultValue: "No \(plural) yet"
                    ))),
                    message: Text(verbatim: context.string("clients.empty.message")),
                    actions: [
                        .primary(Text(verbatim: context.string(LocalizedStringResource(
                            "clients.addClient", defaultValue: "Add \(singular)"
                        ))), id: "add") {},
                        .secondary(Text(verbatim: context.string(LocalizedStringResource(
                            "clients.importClients", defaultValue: "Import \(plural)"
                        ))), id: "import") {},
                        .share(Text(verbatim: context.string("clients.empty.shareLink")), url: url, id: "share")
                    ]
                )
            }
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
}
