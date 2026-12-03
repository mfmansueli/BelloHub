//
//  ClientRememberedLinesDataTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The dated lines go wherever the note goes: the sealed part of the vault (which backup, iCloud and the new iPhone
/// carry as it is), a merge, the exports, and the deletion of the client.
@Suite("Remembered lines in the data", .serialized)
struct ClientRememberedLinesDataTests {
    private let clock = MutableClock()
    private let day = TestClock.date("2026-12-02 15:00")

    private func makeClient(_ name: String, lines: [RememberedLine]?) -> Client {
        Client(name: name, createdAt: TestClock.now, importantNote: "Warm water", rememberedLines: lines)
    }

    private func makeLine(_ text: String) -> RememberedLine { RememberedLine(text: text, since: day, recordID: UUID()) }

    @Test("Lines are sealed with the private part and come back the same")
    func sealedRoundTrip() throws {
        let client = makeClient("Ana", lines: [makeLine("SENTINEL-LINE")])
        let split = try VaultCoding.split(client)
        let plain = try #require(String(data: split.plain, encoding: .utf8))
        #expect(!plain.contains("SENTINEL-LINE"))
        #expect(try VaultCoding.merge(Client.self, plain: split.plain, sensitive: split.sensitive) == client)
    }

    @Test("Both vaults keep the lines, and deleting the client takes them away", arguments: RepositoryFlavor.allCases)
    func keptAndDeleted(_ flavor: RepositoryFlavor) async throws {
        let repository = try flavor.make(clock: clock)
        let client = makeClient("Ana", lines: [makeLine("Mild stinging"), makeLine("Quiet")])
        try await repository.save(client)
        #expect(try await repository.client(id: client.id)?.rememberedLines == client.rememberedLines)
        try await repository.deleteClient(id: client.id)
        #expect(try await repository.client(id: client.id) == nil)
    }

    @Test("A merge keeps both people's lines, each once")
    func merge() {
        let shared = makeLine("Mild stinging")
        let kept = makeClient("Ana", lines: [shared])
        let other = makeClient("Ana C.", lines: [shared, makeLine("mild STINGING"), makeLine("Quiet")])
        let merged = ClientMerger.merged(keeping: kept, merging: other)
        #expect(merged.rememberedLines?.map(\.text) == ["Mild stinging", "Quiet"])
        #expect(ClientMerger.merged(keeping: makeClient("A", lines: nil), merging: makeClient("B", lines: nil))
            .rememberedLines == nil)
    }

    @Test("Her export has the note as she wrote it, then each line with its day")
    func export() {
        let formatters = Formatters(
            locale: Locale(identifier: "en_US"), timeZone: TimeZone(identifier: "America/Sao_Paulo") ?? .gmt,
            currencyCode: "BRL"
        )
        let builder = ExportBundleBuilder(formatters: formatters, locale: Locale(identifier: "en"), now: day)
        let line = makeLine("Mild stinging")
        let csv = builder.clientsTable(ExportSnapshot(clients: [makeClient("Ana", lines: [line])]))
        let cell = csv.rows[0][7]
        #expect(cell.hasPrefix("Warm water\nMild stinging"))
        #expect(cell.contains(formatters.shortDate(day)))
    }
}
