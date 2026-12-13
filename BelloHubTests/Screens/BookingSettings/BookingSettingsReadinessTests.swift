//
//  BookingSettingsReadinessTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What the checklist points her to before her page is online (SET-03, D261): the hours row while they are still the
/// starter week, the services row with its real reason, and what a Go online with something missing lights.
@Suite("BookingSettingsViewModel readiness")
@MainActor
struct BookingSettingsReadinessTests {
    private func makeModel(
        services: [Service] = [], withSource: Bool = true, litDuration: Duration = .seconds(2)
    ) async throws -> (BookingSettingsViewModel, BookingSetupService) {
        let agenda = FakeAgendaRepository()
        for service in services { try await agenda.save(service) }
        let setup = BookingSetupService(repository: FakeBookingSetupRepository(), now: { TestClock.now })
        let profile = ProfessionalProfile(
            displayName: "Maria Silva", regionCode: "BR", timeZoneID: "America/Sao_Paulo", currencyCode: "BRL",
            appLocaleID: "en", createdAt: TestClock.now
        )
        let model = BookingSettingsViewModel(
            service: setup, profile: profile, services: withSource ? agenda : nil, litDuration: litDuration,
            now: { TestClock.now }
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

    /// Her link and her home-visit area: only the services decide.
    private func placed(_ model: BookingSettingsViewModel) async {
        await model.editor.apply {
            $0.slug = "maria-silva"
            $0.workplaceMode = .clientHomes
            $0.serviceArea = "Zona Sul"
        }
    }

    @Test("Services that wait for their values mark the row with the reason, and it opens Set prices (B2)")
    func waitingForValues() async throws {
        let services = [makeService(name: "Brow lamination"), makeService(name: "Henna")]
        let (model, _) = try await makeModel(services: services)
        await placed(model)

        #expect(model.missingMinimums == [.services])
        #expect(model.servicesReadiness.wording == .setPrices(total: 2))
        #expect(model.readiness.state(of: .services) == .missing)
        #expect(model.servicesRowOpensSetPrices)
        #expect(!model.isReadyToGoOnline)
    }

    @Test("One bookable service is enough; the others read as a review and still open Set prices (B4)")
    func reviewOthers() async throws {
        let (model, _) = try await makeModel(services: [pricedService(), makeService(name: "Henna")])
        await placed(model)

        #expect(model.readiness.state(of: .services) == .done)
        #expect(model.servicesReadiness.wording == .review(total: 2, withValue: 1, waiting: 1))
        #expect(model.servicesRowOpensSetPrices)
        #expect(model.isReadyToGoOnline)
    }

    @Test("With every service set the row opens Services; unread services never count as missing")
    func allSet() async throws {
        let (ready, _) = try await makeModel(services: [pricedService()])
        await placed(ready)
        #expect(ready.isReadyToGoOnline && ready.missingMinimums.isEmpty)
        #expect(!ready.servicesRowOpensSetPrices)

        let (unread, _) = try await makeModel(withSource: false)
        await unread.editor.apply { $0.slug = "maria-silva" }
        #expect(unread.missingMinimums.isEmpty, "nothing read is not the same as no service")
        #expect(unread.showMissing(warns: true, keepsLit: false) == nil)
    }

    @Test("Go online with something missing lights the rows in the list's order and shows the warning line (D261)")
    func goOnlineLights() async throws {
        let (model, _) = try await makeModel(services: [makeService()])
        // No link, no place, services without a value.
        let first = model.showMissing(warns: true, keepsLit: true)

        #expect(first == .link, "VoiceOver goes to the first row she sees")
        #expect(model.litRows == [.link, .place, .services])
        #expect(model.missingLineCount == 3)
    }

    @Test("See what's missing lights the rows without the warning line, and the outline goes out by itself")
    func seeWhatsMissing() async throws {
        let (model, _) = try await makeModel(services: [makeService()], litDuration: .milliseconds(20))
        model.showMissing(warns: false, keepsLit: false)

        #expect(model.missingLineCount == nil)
        #expect(!model.litRows.isEmpty)
        #expect(await Wait.untilMain(timeout: .seconds(5)) { model.litRows.isEmpty })
    }

    @Test("With Reduce Motion the outline stays; a row she fixes goes out, and the line counts what is left")
    func keepsLitUntilFixed() async throws {
        let (model, _) = try await makeModel(services: [pricedService()], litDuration: .milliseconds(1))
        model.showMissing(warns: true, keepsLit: true)
        #expect(model.litRows == [.link, .place])

        await model.editor.apply { $0.slug = "maria-silva" }

        #expect(model.litRows == [.place])
        #expect(model.missingLineCount == 1)
        await model.editor.apply {
            $0.workplaceMode = .clientHomes
            $0.serviceArea = "Zona Sul"
        }
        #expect(model.missingLineCount == nil, "nothing missing: the line goes")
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
        #expect(model.readiness.entries.map(\.item) == [.name, .link, .place, .services, .hours])
        #expect(model.readiness.state(of: .link) == .missing && model.readiness.state(of: .services) == .done)
        #expect(model.readiness.state(of: .place) == .missing)
        #expect(model.missingMinimums == [.link, .place])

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
