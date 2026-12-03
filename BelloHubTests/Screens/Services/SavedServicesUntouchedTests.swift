//
//  SavedServicesUntouchedTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The suggestions by country never reach a service she already has: not when she updates the app, changes her
/// professions, her country or her language.
@MainActor
@Suite("Saved services stay as they are")
struct SavedServicesUntouchedTests {
    private let mine = [
        Service(
            name: "Glow Facial", category: "Facial", durationMinutes: 60, priceAmount: 150, followUpWeeks: 4,
            remindBeforeAfterPhotos: true, aftercareTemplate: "", position: 0
        ),
        Service(name: "Haircut", durationMinutes: 45, isActive: false, position: 1)
    ]

    private func world() async throws -> (repository: any ClientRecordRepository, profile: ProfileService) {
        let repository: any ClientRecordRepository = InMemoryClientRecordRepository()
        try await repository.save(ProfessionalProfile(
            displayName: "Maria", regionCode: "BR", timeZoneID: "America/Sao_Paulo", currencyCode: "BRL",
            appLocaleID: "pt-BR", bookingLocaleIDs: ["pt-BR"], professions: [.esthetician], createdAt: TestClock.now
        ))
        try await repository.save(mine)
        let profile = ProfileService(repository: repository)
        await profile.load()
        return (repository, profile)
    }

    @Test("Account, Profession changes her professions and no service")
    func profession() async throws {
        let world = try await world()
        let model = ProfessionEditViewModel(profile: world.profile)
        model.toggle(.hair)
        #expect(await model.saveAsync())
        #expect(world.profile.profile?.professions == [.esthetician, .hair])
        #expect(try await world.repository.services() == mine)
    }

    @Test("Another country, currency and language change no service")
    func region() async throws {
        let world = try await world()
        let model = LanguageRegionViewModel(
            profile: world.profile, bookingSetup: BookingSetupService(repository: world.repository),
            regions: try RegionCatalog.loadBundled(), now: { TestClock.now }
        )
        model.choose(try #require(model.presets.first { $0.code == "US" }))
        await model.saveAsync()
        #expect(world.profile.profile?.regionCode == "US")
        #expect(try await world.repository.services() == mine)
    }

    @Test("A service written by the version before the suggestions by country reads the same, field by field")
    func writtenBefore() throws {
        let id = UUID()
        let json = """
        {"id": "\(id.uuidString)", "name": "Glow Facial", "category": "Facial", "durationMinutes": 60,
         "priceAmount": 150, "priceDisplay": "show", "followUpWeeks": 4, "remindBeforeAfterPhotos": true,
         "aftercareTemplate": "", "isActive": true, "position": 0, "contraindications": [],
         "requiresPatchTest": false, "patchTestHoursBefore": 48}
        """
        let service = try JSONDecoder().decode(Service.self, from: Data(json.utf8))
        #expect(service.id == id && service.name == "Glow Facial" && service.category == "Facial")
        #expect(service.durationMinutes == 60 && service.priceAmount == 150 && service.followUpWeeks == 4)
        #expect(service.remindBeforeAfterPhotos && service.aftercareTemplate == "" && service.isActive)
    }
}
