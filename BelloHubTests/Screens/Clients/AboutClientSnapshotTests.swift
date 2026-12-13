//
//  AboutClientSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// About a client and "Always remember" (W8) in every snapshot cell (`ComponentSnapshot`): the card full and empty, a
/// field she switched off, and the options after a visit, chosen and failed.
@MainActor
@Suite("About a client snapshots")
struct AboutClientSnapshotTests {
    private static let actions = AboutClientActions(editList: { _ in }, editNote: {}, open: { _ in }, add: {})

    @Test("About a client fits in every language, theme, text size and width")
    func card() async {
        var client = makeListedClient(name: "Marina Costa", importantNote: "Prefers warm water")
        client.allergies = ["Latex", "Hyaluronidase"]
        client.sensitivities = ["Mandelic acid"]
        client.preferences = ["Quiet visits"]
        let full = RememberedLines.adding(
            "Reaction: mild stinging with acids", since: TestClock.days(-30), recordID: UUID(), id: UUID(), to: client
        )
        let skin = RecordFieldEntry(key: "skin", name: "Skin type", kind: .choice, value: "Combination")
        let rows = [
            ClientFieldRows.Row(key: "skin", name: "Skin type", setting: nil, entry: skin, switchedOff: nil),
            ClientFieldRows.Row(key: "talk", name: "During the visit", setting: nil, entry: nil, switchedOff: nil)
        ]
        await ComponentSnapshot("AboutClientCard")
            .state("full, a field just made") { context in
                AboutClientCard(
                    rows: Self.rows(full, fields: rows, sources: ["skin": TestClock.days(-1)], context: context),
                    highlightedField: "talk", actions: Self.actions
                )
            }
            .state("an answer just kept") { context in
                AboutClientCard(
                    rows: Self.rows(full, fields: rows, sources: ["skin": TestClock.days(-1)], context: context),
                    highlightedField: "skin", actions: Self.actions
                )
            }
            .state("nothing yet") { context in
                AboutClientCard(
                    rows: Self.rows(makeListedClient(name: "Renata Alves"), context: context), actions: Self.actions
                )
            }
            .sweep()
    }

    private static func rows(
        _ client: Client, fields: [ClientFieldRows.Row] = [], sources: [String: Date] = [:], context: SnapshotContext
    ) -> [AboutClientRow] {
        AboutClientRow.rows(
            client: client, fields: fields, fieldSources: sources, formatters: context.formatters,
            locale: context.locale
        )
    }

    @Test("Always remember fits in every language, theme, text size and width")
    func rememberAlways() async throws {
        let offered = try await makeModel()
        let chosen = try await makeModel()
        await chosen.tapAsync(try #require(chosen.candidates.first))
        let failed = try await makeModel(fails: true)
        await failed.tapAsync(try #require(failed.candidates.first))
        #expect(chosen.lastLine != nil && failed.failed != nil)
        await ComponentSnapshot("RememberAlwaysCard")
            .state("offered") { _ in RememberAlwaysCard(viewModel: offered, firstName: "Marina", onSee: {}) }
            .state("remembered") { _ in RememberAlwaysCard(viewModel: chosen, firstName: "Marina", onSee: {}) }
            .state("not kept") { _ in RememberAlwaysCard(viewModel: failed, firstName: "Marina", onSee: {}) }
            .sweep()
    }

    private func makeModel(fails: Bool = false) async throws -> RememberAlwaysViewModel {
        let repository = InMemoryClientRecordRepository(clock: { TestClock.now })
        let client = makeListedClient(name: "Marina Costa")
        _ = try await repository.save(client)
        let record = TreatmentRecord(
            clientID: client.id, serviceName: "Peel", createdAt: TestClock.now, performedAt: TestClock.days(-1),
            productsUsed: ["Lactic acid", "Panthenol"], resultDetail: "Calmer skin", reaction: "Mild stinging"
        )
        try await repository.save(record)
        await repository.setFailsClientWrites(fails)
        let model = RememberAlwaysViewModel(
            recordID: record.id, repository: repository,
            formatters: Formatters(locale: Locale(identifier: "en_US"), timeZone: .gmt, currencyCode: "USD"),
            locale: Locale(identifier: "en")
        )
        await model.load()
        return model
    }
}
