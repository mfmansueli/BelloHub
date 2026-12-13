//
//  SetupUpgradeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import SwiftData
import Testing

/// M1 for the services: a workspace written by the app before the services by country opens in this one with nothing
/// changed. The texts were printed by that version's own code (a70b504d, the types and `VaultCoding`), not by today's
/// types, so a renamed or lost field fails here. An unfinished setup of that version is not read on: there are no users
/// yet, and the setup no longer carries prices (D259).
@Suite("Upgrade of the services", .serialized)
@MainActor
struct SetupUpgradeTests {
    // MARK: - What the version before wrote

    private struct Row {
        let id: UUID
        let kind: VaultKind
        let textKey: String
        var status: String?
        let json: String
    }

    private static func id(_ text: String) -> UUID { UUID(uuidString: text) ?? UUID() }

    private static let glow = Row(
        id: id("5E000000-0000-4000-8000-000000000001"), kind: .service, textKey: "Glow Facial", status: "active",
        json: """
        {"aftercareTemplate":"","category":"Facial","contraindications":[],"durationMinutes":60,"followUpWeeks":4,\
        "id":"5E000000-0000-4000-8000-000000000001","isActive":true,"name":"Glow Facial","patchTestHoursBefore":48,\
        "position":0,"priceAmount":150.5,"priceDisplay":"show","remindBeforeAfterPhotos":true,\
        "requiresPatchTest":false}
        """
    )

    private static let haircut = Row(
        id: id("5E000000-0000-4000-8000-000000000002"), kind: .service, textKey: "Haircut", status: "inactive",
        json: """
        {"category":"Hair","contraindications":[],"durationMinutes":45,\
        "id":"5E000000-0000-4000-8000-000000000002","isActive":false,"name":"Haircut","patchTestHoursBefore":48,\
        "position":1,"priceDisplay":"show","remindBeforeAfterPhotos":false,"requiresPatchTest":false}
        """
    )

    private static let peeling = Row(
        id: id("5E000000-0000-4000-8000-000000000003"), kind: .service, textKey: "Peeling da Maria", status: "active",
        json: """
        {"aftercareTemplate":"No sun","category":"Facial","contraindications":["pregnancy"],"durationMinutes":35,\
        "followUpWeeks":10,"id":"5E000000-0000-4000-8000-000000000003","isActive":true,"name":"Peeling da Maria",\
        "patchTestHoursBefore":24,"position":2,"priceAmount":90,"priceDisplay":"startingFrom",\
        "remindBeforeAfterPhotos":false,"requiresPatchTest":true,"timing":{"cleanupMinutes":10,"prepMinutes":5,\
        "processingMinutes":0,"processingStartMinutes":0}}
        """
    )

    private static let profile = Row(
        id: id("B3110000-0000-4000-8000-000000000001"), kind: .profile, textKey: "Maria Silva",
        json: """
        {"appLocaleID":"pt-BR","bookingLocaleIDs":["pt-BR"],"businessName":"Studio M","clientTerm":"client",\
        "createdAt":800000000,"currencyCode":"BRL","displayName":"Maria Silva",\
        "id":"B3110000-0000-4000-8000-000000000001","professions":["esthetician","hair"],"regionCode":"BR",\
        "timeZoneID":"America\\/Sao_Paulo","updatedAt":800000000,"vocabulary":[]}
        """
    )

    private static let tag = Row(
        id: id("7A000000-0000-4000-8000-000000000001"), kind: .tag, textKey: "VIP",
        json: """
        {"colorToken":"rose","id":"7A000000-0000-4000-8000-000000000001","name":"VIP","position":0}
        """
    )

    private static let workspace = [glow, haircut, peeling, profile, tag]

    // MARK: - Helpers

    /// A store file holding the workspace, closed, as the version before left it.
    private func writeWorkspace(at url: URL) throws {
        let container = try VaultContainerFactory.make(storage: .file(url))
        let context = ModelContext(container)
        for row in Self.workspace {
            let item = VaultItem(id: row.id, kindRaw: row.kind.rawValue, createdAt: .now, updatedAt: .now)
            item.textKey = row.textKey
            item.statusRaw = row.status
            item.plain = Data(row.json.utf8)
            context.insert(item)
        }
        try context.save()
    }

    private func stored(_ row: Row, in container: ModelContainer) throws -> String? {
        let id = row.id
        let items = try ModelContext(container).fetch(FetchDescriptor<VaultItem>(predicate: #Predicate { $0.id == id }))
        return items.first.flatMap { String(bytes: $0.plain, encoding: .utf8) }
    }

    private func withStore(
        _ body: (ModelContainer, SwiftDataClientRecordRepository) async throws -> Void
    ) async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("setup-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("vault.store")
        try writeWorkspace(at: url)
        let container = try VaultContainerFactory.make(storage: .file(url))
        let codec = VaultFieldCodec(keys: FixedKeyProvider(key: SymmetricKey(size: .bits256)))
        try await body(container, SwiftDataClientRecordRepository(modelContainer: container, codec: codec))
    }

    // MARK: - A finished workspace

    @Test("Every service opens with each value as it was, and the profile and the tag with them")
    func workspaceOpens() async throws {
        try await withStore { _, repository in
            let services = try await repository.services()
            #expect(services.map(\.id) == [Self.glow.id, Self.haircut.id, Self.peeling.id])
            let (glow, haircut, peeling) = (services[0], services[1], services[2])
            #expect(glow.name == "Glow Facial" && glow.category == "Facial" && glow.durationMinutes == 60)
            #expect(glow.priceAmount == Decimal(string: "150.5") && glow.priceDisplay == .show)
            #expect(glow.followUpWeeks == 4 && glow.remindBeforeAfterPhotos && glow.aftercareTemplate == "")
            #expect(!haircut.isActive && haircut.priceAmount == nil && haircut.followUpWeeks == nil)
            #expect(haircut.aftercareTemplate == nil && haircut.timing == nil && haircut.position == 1)
            #expect(peeling.priceAmount == 90 && peeling.priceDisplay == .startingFrom && peeling.followUpWeeks == 10)
            #expect(peeling.contraindications == ["pregnancy"] && peeling.requiresPatchTest)
            #expect(peeling.patchTestHoursBefore == 24 && peeling.aftercareTemplate == "No sun")
            #expect(peeling.timing == VisitTiming(prepMinutes: 5, cleanupMinutes: 10))

            let profile = try #require(try await repository.profile())
            #expect(profile.professions == [.esthetician, .hair] && profile.regionCode == "BR")
            #expect(profile.businessName == "Studio M" && profile.currencyCode == "BRL")
            #expect(try await repository.tags().map(\.name) == ["VIP"])
        }
    }

    @Test("Another profession, country and language later, the services are the same bytes in the store")
    func servicesAreNeverRewritten() async throws {
        try await withStore { container, repository in
            let vault = VaultService(repository: repository)
            let profile = ProfileService(vault: vault)
            await profile.load()
            let professions = ProfessionEditViewModel(profile: profile)
            await professions.toggleAsync(.lash)
            #expect(profile.profile?.professions.contains(.lash) == true)
            let region = LanguageRegionViewModel(
                profile: profile, bookingSetup: BookingSetupService(repository: repository),
                regions: try RegionCatalog.loadBundled(), now: { TestClock.now }
            )
            region.choose(try #require(region.presets.first { $0.code == "US" }))
            await region.saveAsync()
            #expect(try await repository.profile()?.regionCode == "US")
            for row in [Self.glow, Self.haircut, Self.peeling] {
                #expect(try stored(row, in: container) == row.json)
            }
            // Saving them as they were read loses and adds nothing either.
            try await repository.save(try await repository.services())
            for row in [Self.glow, Self.haircut, Self.peeling] {
                #expect(try stored(row, in: container) == row.json)
            }
        }
    }
}
