//
//  SetupUpgradeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import SwiftData
import Testing

/// M1 for the services and the setup: a workspace and an unfinished setup written by the app before the services by
/// country open in this one with nothing changed. The texts were printed by that version's own code (a70b504d, the
/// types, `VaultCoding` and `OnboardingProgress`), not by today's types, so a renamed or lost field fails here.
@Suite("Upgrade of the services and the unfinished setup", .serialized)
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

    /// A setup in the United States left on the first-service step: a first service, three extras (one no list has any
    /// more, one under an earlier key), her own duration and prices, and a service she typed.
    private static let progress = """
    {"draft":{"bookingLocaleIDs":["en","es-MX"],"businessName":"Studio M","chosenSlug":"studio-m",\
    "clientTerm":"client","clientWhatsApp":"(212) 555-0100","clientWhatsAppRegionCode":"US","currencyCode":"USD",\
    "customServices":[{"category":"Brows","followUpWeeks":3,"id":"D5000000-0000-4000-8000-000000000001",\
    "minutes":30,"name":"Brow design","priceAmount":40,"remindsPhotos":false,"sharesAftercare":true}],\
    "customTags":["Friend"],"displayName":"Maria Silva","fieldOverrides":{"hair.formula":false},\
    "firstServiceKey":"hair.cut","intakeOverrides":{},"localization":"en","professions":["makeup","hair"],\
    "recordProfession":"hair","regionCode":"US",\
    "selectedServiceKeys":["hair.cut","makeup.social","makeup.bridal","hair.color"],"selectedTagKeys":["hair.vip"],\
    "serviceArea":"Brooklyn","serviceMinutes":{"makeup.bridal":150},\
    "servicePrices":{"hair.blowdry":35,"makeup.social":80.5},"timeZoneID":"America\\/New_York","vocabulary":[],\
    "workplaceMode":"both"},"stepName":"services"}
    """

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
            professions.toggle(.lash)
            #expect(await professions.saveAsync())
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

    // MARK: - An unfinished setup

    private func makeModel(
        in defaults: UserDefaults, repository: any ClientRecordRepository
    ) throws -> OnboardingViewModel {
        OnboardingViewModel(
            draft: makeDraft(professions: [], name: ""),
            catalog: SetupCatalog(
                professions: try ProfessionCatalog.loadBundled(localization: .en),
                services: try ServiceCatalog.loadBundled(localization: .en)
            ),
            profile: ProfileService(vault: VaultService(repository: repository)),
            regions: try RegionCatalog.loadBundled(),
            progress: OnboardingProgressStore(defaults: defaults, userID: "user-1"), now: { TestClock.now },
            onFinished: {}
        )
    }

    @Test("The setup resumes on its step with everything she had typed and chosen, with the shipped lists")
    func setupResumes() throws {
        let suite = "setup-upgrade-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(Data(Self.progress.utf8), forKey: "onboarding.progress.user-1")
        let model = try makeModel(in: defaults, repository: InMemoryClientRecordRepository())
        let draft = model.draft

        #expect(model.step == .services && model.canContinue)
        #expect(draft.displayName == "Maria Silva" && draft.businessName == "Studio M")
        #expect(draft.regionCode == "US" && draft.currencyCode == "USD" && draft.timeZoneID == "America/New_York")
        #expect(draft.localization == .en && draft.bookingLocaleIDs == ["en", "es-MX"])
        #expect(draft.professions == [.makeup, .hair] && draft.recordProfession == .hair)
        #expect(draft.selectedTagKeys == ["hair.vip"] && draft.customTags == ["Friend"])
        #expect(draft.fieldOverrides == ["hair.formula": false] && draft.intakeOverrides.isEmpty)
        #expect(draft.clientWhatsApp == "(212) 555-0100" && draft.clientWhatsAppRegionCode == "US")
        #expect(draft.workplaceMode == .both && draft.serviceArea == "Brooklyn" && draft.chosenSlug == "studio-m")
        #expect(draft.clientTerm == .client && draft.vocabulary.isEmpty && draft.location == nil)
        // A price she typed and then did not choose waits on the row.
        let blowout = try #require(model.serviceList.row(.suggestion("hair.blowdry")))
        #expect(!blowout.isChosen && blowout.service.priceAmount == 35)
    }

    @Test("Finished here, the setup saves the same five services the version before would have saved")
    func setupFinishes() async throws {
        let suite = "setup-upgrade-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(Data(Self.progress.utf8), forKey: "onboarding.progress.user-1")
        let container = try VaultContainerFactory.make(storage: .inMemory)
        let repository = SwiftDataClientRecordRepository(
            modelContainer: container, codec: VaultFieldCodec(keys: FixedKeyProvider(key: SymmetricKey(size: .bits256)))
        )
        await (try makeModel(in: defaults, repository: repository)).finishAsync()

        let services = try await repository.services()
        #expect(services.first?.name == "Haircut", "her first service is still first")
        let byName = Dictionary(uniqueKeysWithValues: services.map { ($0.name, $0) })
        let names: Set = ["Haircut", "Social Makeup", "Bridal Makeup", "Color", "Brow design"]
        #expect(Set(byName.keys) == names)
        #expect(byName["Haircut"]?.durationMinutes == 45 && byName["Haircut"]?.followUpWeeks == 6)
        // A suggestion lands in its ready-made category since the services plan (D181): a haircut is "Cut".
        #expect(byName["Haircut"]?.category == "Cut" && byName["Haircut"]?.priceAmount == nil)
        #expect(byName["Social Makeup"]?.durationMinutes == 60)
        #expect(byName["Social Makeup"]?.remindBeforeAfterPhotos == true)
        #expect(byName["Social Makeup"]?.priceAmount == Decimal(string: "80.5"))
        #expect(byName["Bridal Makeup"]?.durationMinutes == 150 && byName["Bridal Makeup"]?.followUpWeeks == nil)
        #expect(byName["Color"]?.durationMinutes == 120 && byName["Color"]?.followUpWeeks == 8)
        #expect(services.filter { $0.name != "Brow design" }.allSatisfy { $0.aftercareTemplate == nil })
        let own = try #require(byName["Brow design"])
        #expect(own.id == Self.id("D5000000-0000-4000-8000-000000000001") && own.priceAmount == 40)
        #expect(own.durationMinutes == 30 && own.followUpWeeks == 3 && own.category == "Brows")
        #expect(!own.remindBeforeAfterPhotos && own.aftercareTemplate == "")
        #expect(try await repository.profile()?.professions == [.makeup, .hair])
        #expect(defaults.data(forKey: "onboarding.progress.user-1") == nil, "nothing is left to resume")
    }
}
