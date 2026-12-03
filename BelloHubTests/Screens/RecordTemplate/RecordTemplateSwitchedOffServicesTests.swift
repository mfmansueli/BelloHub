//
//  RecordTemplateSwitchedOffServicesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// FT-03: a record field set for a service she switched off keeps that service. The summary and "Ask this field
/// for…" still name it, so a save never drops it in silence; only a deleted service stops narrowing the field.
@MainActor
@Suite("RecordTemplateViewModel: switched-off services")
struct RecordTemplateSwitchedOffServicesTests {
    @Test("A switched-off service the field is set for is named in the summary and listed in the sheet")
    func switchedOffServiceStays() async throws {
        let business = FakeBusinessRepository()
        await business.seed(TagsRecordFixtures.result(professions: [.esthetician]))
        let profile = ProfileService(repository: business)
        await profile.load()
        let agenda = InMemoryClientRecordRepository()
        let facial = Service(name: "Facial", durationMinutes: 60)
        let lashes = Service(name: "Lash lift", durationMinutes: 60, isActive: false)
        let gone = UUID()
        await agenda.save(facial)
        await agenda.save(lashes)
        let model = RecordTemplateViewModel(
            profile: profile, catalog: makeCatalog(), services: agenda, now: { TestClock.now }
        )
        await model.loadAsync()

        let skin = try #require(model.standardFields(for: .esthetician).first { $0.key == "est.skin" })
        var draft = RecordFieldDraft(editing: skin, answers: model.quickAnswers(of: skin))
        draft.serviceIDs = [lashes.id, gone]
        #expect(await model.updateField("est.skin", with: draft))
        let field = try #require(model.standardFields(for: .esthetician).first { $0.key == "est.skin" })

        #expect(model.services.map(\.id) == [facial.id], "only active services are offered to add")
        #expect(model.servicesToChoose(chosen: field.serviceIDs).map(\.id) == [facial.id, lashes.id])
        #expect(model.servicesSummary(of: field) == "Lash lift", "a deleted service is not named")
        #expect(field.applies(toService: facial.id, existing: [facial.id, lashes.id]) == false)
    }
}
