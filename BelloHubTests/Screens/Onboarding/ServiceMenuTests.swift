//
//  ServiceMenuTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServiceMenu")
struct ServiceMenuTests {
    private let catalog = makeSetupCatalog()

    private func menu(_ professions: [ProfessionID], _ region: String = "BR") -> ServiceMenu {
        ServiceMenu(professions: professions, regionCode: region, catalog: catalog)
    }

    @Test("A section per profession, in the order she chose them, with the country's services")
    func sections() {
        let menu = menu([.hair, .esthetician])
        #expect(menu.sections.map(\.title) == ["Hair stylist", "Esthetician"])
        #expect(menu.services.map(\.key) == ["hair.cut", "hair.gloss", "est.glow", "est.peel", "est.consult"])
        #expect(menu.service("est.glow")?.category == "Facial" && menu.service("est.mask") == nil)
        #expect(self.menu([]).services.isEmpty)
    }

    @Test("Two services of the same name: the one with a wording of its own takes it, only while both are shown")
    func sharedNames() {
        #expect(menu([.hair, .other]).service("hair.cut")?.name == "Haircut")
        #expect(menu([.hair, .other]).service("other.cut")?.name == "Barber Cut")
        #expect(menu([.other, .hair]).service("other.cut")?.name == "Barber Cut")
        #expect(menu([.other]).service("other.cut")?.name == "Haircut")
    }

    @Test("What starts chosen leaves out a service she already has under that name")
    func preselected() {
        #expect(menu([.esthetician]).preselected(for: .esthetician) == ["est.glow", "est.consult"])
        #expect(menu([.esthetician]).preselected(for: .esthetician, besides: ["glow FACIAL"]) == ["est.consult"])
        #expect(menu([.esthetician]).preselected(for: .hair).isEmpty)
        let besides = menu([.esthetician]).keys(of: .esthetician, besides: ["peel", "CONSULTATION"])
        #expect(besides == ["est.glow", "est.peel"])
    }
}
