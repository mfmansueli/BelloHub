//
//  SetupFoldTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The owner's account held eight "Regular" tags and three "Glow Facial" services after the setup ran on two iPhones
/// and after reinstalls (2026-12-07). A setup now adds only what she does not have yet.
@Suite("SetupFold")
struct SetupFoldTests {
    private func makeService(_ name: String, id: UUID = UUID(), kind: ServiceKind? = nil) -> Service {
        Service(id: id, name: name, category: "Face", durationMinutes: 60, kind: kind)
    }

    private func makeTag(_ name: String, id: UUID = UUID()) -> BelloHub.Tag {
        BelloHub.Tag(id: id, name: name, colorToken: "rose", position: 0)
    }

    private func makeResult(services: [Service], tags: [BelloHub.Tag]) -> OnboardingResult {
        OnboardingResult(
            profile: ProfessionalProfile(
                displayName: "Maria", regionCode: "BR", timeZoneID: "America/Sao_Paulo", currencyCode: "BRL",
                appLocaleID: "pt-BR", createdAt: TestClock.now
            ),
            services: services, tags: tags, template: RecordTemplate(fields: [], intake: [], updatedAt: TestClock.now)
        )
    }

    @Test("On an empty vault everything is written")
    func emptyVault() {
        let result = makeResult(services: [makeService("Glow Facial")], tags: [makeTag("Regular")])
        let writes = SetupFold.writes(for: result, services: [], tags: [], hasTemplate: false)
        #expect(writes.services == result.services)
        #expect(writes.tags == result.tags)
        #expect(writes.template == result.template)
        #expect(writes.profile == result.profile)
    }

    @Test("A service or tag she has by name (any case or accent) is left out; a new one is added")
    func byName() {
        let result = makeResult(
            services: [makeService("Glow facial"), makeService("Limpeza de pele")],
            tags: [makeTag("regular"), makeTag("Pele sensível")]
        )
        let writes = SetupFold.writes(
            for: result, services: [makeService("Glow Facial")], tags: [makeTag("Regular"), makeTag("Pele Sensivel")],
            hasTemplate: true
        )
        #expect(writes.services.map(\.name) == ["Limpeza de pele"])
        #expect(writes.tags.isEmpty)
        #expect(writes.template == nil, "her template stays")
    }

    @Test("Her own row keeps its id and is stored again; a package and a service may share a name")
    func sameIDAndKinds() {
        let id = UUID()
        let result = makeResult(services: [makeService("Glow Facial", id: id), makeService("Peel", kind: .package)],
                                tags: [])
        let writes = SetupFold.writes(
            for: result, services: [makeService("Glow Facial", id: id), makeService("Peel")], tags: [],
            hasTemplate: false
        )
        #expect(writes.services.map(\.name) == ["Glow Facial", "Peel"])
    }
}
