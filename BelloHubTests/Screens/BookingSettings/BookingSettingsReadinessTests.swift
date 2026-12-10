//
//  BookingSettingsReadinessTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What the checklist and the link card point her to before her page is online (SET-03, SET-16): the hours row while
/// they are still the starter week, and "Add a service" instead of a "Go online" that would fail.
@Suite("BookingSettingsViewModel readiness")
@MainActor
struct BookingSettingsReadinessTests {
    private func makeModel(
        services: [Service] = [], withSource: Bool = true
    ) async throws -> (BookingSettingsViewModel, BookingSetupService) {
        let agenda = FakeAgendaRepository()
        for service in services { try await agenda.save(service) }
        let setup = BookingSetupService(repository: FakeBookingSetupRepository(), now: { TestClock.now })
        let profile = ProfessionalProfile(
            displayName: "Maria Silva", regionCode: "BR", timeZoneID: "America/Sao_Paulo", currencyCode: "BRL",
            appLocaleID: "en", createdAt: TestClock.now
        )
        let model = BookingSettingsViewModel(
            service: setup, profile: profile, services: withSource ? agenda : nil, now: { TestClock.now }
        )
        await model.loadAsync()
        return (model, setup)
    }

    /// A service a client can book (D215: a time and a price).
    private func pricedService() -> Service {
        var service = makeService()
        service.priceAmount = 250
        return service
    }

    @Test("With an address and no active service the card opens Services instead of a Go online that would fail")
    func needsService() async throws {
        var off = makeService(name: "Brow lamination")
        off.isActive = false
        let (model, _) = try await makeModel(services: [off])
        #expect(!model.needsServiceToGoOnline, "no address yet: the card asks for one first")

        await model.editor.apply { $0.slug = "maria-silva" }

        #expect(model.needsServiceToGoOnline)
        #expect(!model.isReadyToGoOnline)
    }

    @Test("An active service, or services that could not be read, keep Go online")
    func keepsGoOnline() async throws {
        let (ready, _) = try await makeModel(services: [pricedService()])
        await ready.editor.apply {
            $0.slug = "maria-silva"
            $0.workplaceMode = .clientHomes
            $0.serviceArea = "Zona Sul"
        }
        #expect(!ready.needsServiceToGoOnline && ready.isReadyToGoOnline)
        #expect(ready.missingMinimums.isEmpty)

        let (unread, _) = try await makeModel(withSource: false)
        await unread.editor.apply { $0.slug = "maria-silva" }
        #expect(!unread.needsServiceToGoOnline, "nothing read is not the same as no service")
    }

    @Test("The hours row flags the starter week until she stores hours of her own")
    func starterHours() async throws {
        let (model, _) = try await makeModel()
        #expect(model.hoursAreStarter)

        await model.setBuffer(20)

        #expect(!model.hoursAreStarter)
    }

    @Test("The checklist is the setup's: link, where she sees clients (by her mode), services and hours (D115)")
    func sharedChecklist() async throws {
        let (model, _) = try await makeModel(services: [pricedService()])
        #expect(model.readiness.entries.map(\.item) == [.link, .place, .services, .hours])
        #expect(model.readiness.state(of: .link) == .missing && model.readiness.state(of: .services) == .done)
        #expect(model.readiness.state(of: .place) == .missing)
        #expect(model.missingMinimums == [.link, .place], "Go online opens the link first")

        await model.editor.apply {
            $0.slug = "maria-silva"
            $0.workplaceMode = .clientHomes
            $0.serviceArea = "Zona Sul"
        }
        #expect(model.readiness.state(of: .link) == .done)
        #expect(model.readiness.state(of: .place) == .done, "home visits are set by the area alone")
        #expect(model.readiness.canGoOnline)
    }
}
