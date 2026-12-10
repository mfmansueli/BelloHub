//
//  OnboardingWorkplaceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Where do you see clients?" and Ready's link in the setup (D115).
@MainActor
@Suite("Onboarding workplace and Ready link")
struct OnboardingWorkplaceTests {
    private struct Rig {
        let model: OnboardingViewModel
        let bookingSetup: BookingSetupService
    }

    private final class Checks {
        var slugs: [String] = []
    }

    private func makeRig(answer: SlugAvailability? = nil, checks: Checks = Checks()) throws -> Rig {
        let vault = VaultService(repository: InMemoryClientRecordRepository())
        let bookingSetup = BookingSetupService(vault: vault)
        let model = OnboardingViewModel(
            draft: makeDraft(professions: [], name: "Maria"), catalog: makeSetupCatalog(),
            profile: ProfileService(vault: vault), regions: try RegionCatalog.loadBundled(),
            bookingSetup: bookingSetup, deviceTimeZoneID: "America/Sao_Paulo", now: { TestClock.now },
            slugCheck: { slug in
                checks.slugs.append(slug)
                guard let answer else { throw BookingRepositoryError.notPublishedYet }
                return answer
            },
            onFinished: {}
        )
        model.toggle(.hair)
        return Rig(model: model, bookingSetup: bookingSetup)
    }

    private func makeLocation(country: String = "BR") -> BusinessLocation {
        BusinessLocation(street: "Rua Augusta, 1200", city: "São Paulo", countryCode: country)
    }

    @Test("Untouched, she works at her place; the area is cut at 80 characters")
    func modeAndArea() throws {
        let model = try makeRig().model
        #expect(model.workplaceMode == .studio && model.draft.workplaceMode == nil)
        model.setWorkplaceMode(.clientHomes)
        model.setServiceArea(String(repeating: "z", count: 120))
        #expect(model.draft.serviceArea?.count == BookingSetup.serviceAreaLimit)
    }

    @Test("The time zone is chosen from her country's zones and stored in her profile (D215)")
    func timeZoneFromTheCountry() throws {
        let model = try makeRig().model
        let brazil = try #require(model.regions.preset(for: "BR"))
        #expect(model.timeZoneOptions == brazil.timeZones)
        model.setTimeZone("America/Manaus")
        #expect(model.draft.timeZoneID == "America/Manaus")
        model.setTimeZone("Europe/Rome")
        #expect(model.draft.timeZoneID == "America/Manaus")
        let italy = try #require(model.regions.preset(for: "IT"))
        model.setRegion(italy)
        #expect(model.timeZoneOptions == ["Europe/Rome"] && model.draft.timeZoneID == "Europe/Rome")
    }

    @Test("Another country drops an address picked in the old one")
    func regionDropsAddress() throws {
        let rig = try makeRig()
        rig.model.setLocation(makeLocation())
        let brazil = try #require(rig.model.regions.preset(for: "BR"))
        rig.model.setRegion(brazil)
        #expect(rig.model.draft.location != nil)
        let portugal = try #require(rig.model.regions.preset(for: "PT"))
        rig.model.setRegion(portugal)
        #expect(rig.model.draft.location == nil)
    }

    @Test("Her place stores the address and no area; home visits store the area and no address")
    func storedByMode() async throws {
        let place = try makeRig()
        place.model.setWorkplaceMode(.studio)
        place.model.setLocation(makeLocation())
        place.model.setServiceArea("Zona Sul")
        await place.model.finishAsync()
        #expect(place.bookingSetup.setup.workplaceMode == .studio)
        #expect(place.bookingSetup.setup.location?.street == "Rua Augusta, 1200")
        #expect(place.bookingSetup.setup.serviceArea == nil)
        #expect(place.bookingSetup.isStarterAvailability, "the suggested week stays a suggestion")

        let homes = try makeRig()
        homes.model.setWorkplaceMode(.clientHomes)
        homes.model.setLocation(makeLocation())
        homes.model.setServiceArea("  Zona Sul  ")
        await homes.model.finishAsync()
        #expect(homes.bookingSetup.setup.workplaceMode == .clientHomes)
        #expect(homes.bookingSetup.setup.location == nil)
        #expect(homes.bookingSetup.setup.serviceArea == "Zona Sul")
        #expect(homes.bookingSetup.isStarterAvailability)
    }

    @Test("Ready offers the first suggestion from her names, checks it, and stores it when free")
    func readyLinkFree() async throws {
        let checks = Checks()
        let rig = try makeRig(answer: .available, checks: checks)
        rig.model.setBusinessName("Studio Bella")
        let expected = BookingSlug.suggestions(displayName: "Maria", businessName: "Studio Bella").first
        #expect(rig.model.readySlug == expected)

        await rig.model.checkReadyLinkAsync()
        #expect(checks.slugs == [rig.model.readySlug])
        #expect(rig.model.readyReadiness.state(of: .link) == .done)
        await rig.model.finishAsync()
        #expect(rig.bookingSetup.setup.slug == expected)
    }

    @Test("A taken suggestion is flagged and not stored; the link she chooses replaces it")
    func readyLinkTaken() async throws {
        let rig = try makeRig(answer: .taken)
        await rig.model.checkReadyLinkAsync()
        #expect(rig.model.readyLinkCheck == .taken)
        #expect(rig.model.readyReadiness.state(of: .link) == .missing)
        #expect(rig.model.slugToStore == nil)

        rig.model.chooseSlug("maria-cabelos")
        #expect(rig.model.readySlug == "maria-cabelos" && rig.model.draft.chosenSlug == "maria-cabelos")
        rig.model.chooseSlug("a")
        #expect(rig.model.readySlug == "maria-cabelos", "an address the rules refuse is ignored")
    }

    @Test("Ready's place row follows her mode, and is required (D215)")
    func readyPlace() throws {
        let model = try makeRig().model
        #expect(model.readyReadiness.state(of: .place) == .missing)
        model.setWorkplaceMode(.clientHomes)
        model.setServiceArea("Zona Sul")
        #expect(model.readyReadiness.state(of: .place) == .done)
        model.setWorkplaceMode(.studio)
        #expect(model.readyReadiness.state(of: .place) == .missing, "an area is not an address")
    }

    @Test("Going back from Ready to a step keeps the choices")
    func goBackTo() throws {
        let model = try makeRig().model
        model.goNext()
        model.goNext()
        model.goNext()
        model.goNext()
        #expect(model.step == .ready)
        model.goBack(to: .workplace)
        #expect(model.step == .workplace && model.draft.professions == [.hair])
    }
}
