//
//  LanguageRegionTimeZoneTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// SET-12: the business time zone is shown and changed in Language and region; SET-22: leaving with changes asks.
@MainActor
@Suite("Language and region time zone")
struct LanguageRegionTimeZoneTests {
    private let catalog = (try? RegionCatalog.loadBundled()) ?? RegionCatalog(presets: [])

    private func draft(zone: String) -> LanguageRegionDraft {
        LanguageRegionDraft(
            regionCode: "BR", localization: .ptBR, currencyCode: "BRL", bookingLocaleIDs: ["pt-BR", "en"],
            timeZoneID: zone
        )
    }

    @Test("The menu offers the region's zones, then the iPhone's and hers, once each")
    func options() throws {
        let brazil = try #require(catalog.preset(for: "BR"))
        let options = LanguageRegionRules.timeZoneOptions(
            current: "America/Manaus", phone: "Europe/Lisbon", preset: brazil
        )
        #expect(Array(options.prefix(4)) == brazil.timeZones)
        #expect(options.last == "Europe/Lisbon")
        #expect(Set(options).count == options.count)
        let invalid = LanguageRegionRules.timeZoneOptions(current: "Not/AZone", phone: nil, preset: nil)
        #expect(!invalid.contains("Not/AZone"))
    }

    @Test("A new region keeps a zone it uses, else takes the iPhone's when the region uses it, else its first")
    func regionChangesTheZone() throws {
        let usa = try #require(catalog.preset(for: "US"))
        let portugal = try #require(catalog.preset(for: "PT"))
        let brazil = try #require(catalog.preset(for: "BR"))

        #expect(LanguageRegionRules.choosing(brazil, in: draft(zone: "America/Manaus")).timeZoneID == "America/Manaus")
        let phoneInUS = LanguageRegionRules.choosing(
            usa, in: draft(zone: "America/Sao_Paulo"), phoneZoneID: "America/Chicago"
        )
        #expect(phoneInUS.timeZoneID == "America/Chicago")
        #expect(LanguageRegionRules.choosing(portugal, in: draft(zone: "America/Sao_Paulo"), phoneZoneID: "Asia/Tokyo")
            .timeZoneID == "Europe/Lisbon")
    }

    @Test("A zone reads with its name, and its city only beside another zone of that name (TimeZoneLabelTests)")
    func label() {
        let english = Locale(identifier: "en_US")
        let usa = ["America/New_York", "America/Chicago", "America/Detroit"]
        #expect(TimeZoneLabel.text("America/Chicago", among: usa, locale: english) == "Central Time")
        #expect(TimeZoneLabel.text("America/New_York", among: usa, locale: english) == "Eastern Time · New York")
    }

    @Test("Saving a new zone writes it to the profile and moves her stored hours to it; until then Back asks")
    func savingTheZone() async throws {
        let repository: any ClientRecordRepository = InMemoryClientRecordRepository()
        try await repository.save(ProfessionalProfile(
            displayName: "Maria Silva", regionCode: "BR", timeZoneID: "America/Sao_Paulo", currencyCode: "BRL",
            appLocaleID: "pt-BR", bookingLocaleIDs: ["pt-BR", "en"], createdAt: TestClock.now
        ))
        let profile = ProfileService(repository: repository)
        await profile.load()
        let bookingSetup = BookingSetupService(repository: repository)
        try await bookingSetup.saveAvailability(.starter(timeZoneID: "America/Sao_Paulo"))
        let viewModel = LanguageRegionViewModel(
            profile: profile, bookingSetup: bookingSetup, regions: try RegionCatalog.loadBundled(),
            phoneZoneID: "America/Sao_Paulo", now: { TestClock.now }
        )
        #expect(viewModel.draft.timeZoneID == "America/Sao_Paulo")
        #expect(!viewModel.hasUnsavedChanges)

        viewModel.setTimeZone("America/Manaus")
        #expect(viewModel.hasUnsavedChanges && viewModel.canSave)
        #expect(viewModel.timeZone.identifier == "America/Manaus", "the previews read the new clock")

        await viewModel.saveAsync()

        #expect(profile.profile?.timeZoneID == "America/Manaus")
        #expect(bookingSetup.availability.timeZoneID == "America/Manaus")
        #expect(!viewModel.hasUnsavedChanges)
    }
}
