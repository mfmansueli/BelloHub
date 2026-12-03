//
//  RecordTemplateRequiredTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

private typealias Fixtures = RecordTemplateFixtures

@Suite("Record fields needed to finalize, and fields per service")
struct RecordTemplateRequiredTests {
    private let later = Fixtures.later

    /// The field as the editor saves it: the draft she opened with, changed.
    private func saving(
        _ key: String, in template: RecordTemplate, at now: Date, _ change: (inout RecordFieldDraft) -> Void
    ) throws -> RecordTemplate {
        let field = try #require(template.fields.first { $0.key == key })
        var draft = RecordFieldDraft(editing: field)
        change(&draft)
        return try RecordTemplateEditor.updating(
            key, with: draft, in: template, scope: Fixtures.scope, now: now
        ).get()
    }

    @Test("A field is marked as needed to finalize, and marking it again changes nothing")
    func markRequired() throws {
        let template = Fixtures.makeTemplate()
        let marked = try saving("est.skin", in: template, at: later) { $0.isRequired = true }
        #expect(marked.fields.first { $0.key == "est.skin" }?.isRequired == true)
        #expect(marked.updatedAt == later)
        let again = try saving("est.skin", in: marked, at: TestClock.days(2)) { $0.isRequired = true }
        #expect(again == marked)
    }

    @Test("A field narrowed to services keeps her order without duplicates; empty means every service")
    func services() throws {
        let brow = UUID()
        let facial = UUID()
        let template = Fixtures.makeTemplate()
        let narrowed = try saving("est.skin", in: template, at: later) { $0.serviceIDs = [brow, facial, brow] }
        let field = narrowed.fields.first { $0.key == "est.skin" }
        #expect(field?.serviceIDs == [brow, facial])
        #expect(field?.applies(toService: brow) == true)
        #expect(field?.applies(toService: UUID()) == false)
        #expect(field?.applies(toService: nil) == true, "no service known yet: every field is asked")
        #expect(RecordFieldSetting(profession: .esthetician, key: "x", isOn: true).applies(toService: brow))
        // Her only chosen services were deleted: the field is asked everywhere again.
        #expect(field?.applies(toService: UUID(), existing: [UUID()]) == true)
        // `existing` holds her services on and off: a switched-off one still narrows the field (FT-03).
        #expect(field?.applies(toService: UUID(), existing: [brow]) == false)
        #expect(field?.applies(toService: brow, existing: [brow]) == true)
    }

    @Test("A field saved before these settings existed reads as optional and asked for every service")
    func oldFieldDecodes() throws {
        let json = #"{"profession":"esthetician","key":"est.skin","isOn":true}"#
        let field = try JSONDecoder().decode(RecordFieldSetting.self, from: Data(json.utf8))
        #expect(!field.isRequired)
        #expect(field.serviceIDs.isEmpty)
    }

    @Test("The form asks only the fields of the visit's service, marks the needed ones, and shows them unfolded")
    func formFields() {
        let brow = UUID()
        let template = RecordTemplate(
            fields: [
                RecordFieldSetting(profession: .esthetician, key: "custom-a", customName: "Shape", isOn: true,
                                   serviceIDs: [brow]),
                RecordFieldSetting(profession: .esthetician, key: "custom-b", customName: "Pressure", isOn: true,
                                   isRequired: true),
                RecordFieldSetting(profession: .esthetician, key: "custom-c", customName: "Mood", isOn: true),
                RecordFieldSetting(profession: .esthetician, key: "custom-d", customName: "Music", isOn: true),
                RecordFieldSetting(profession: .esthetician, key: "custom-e", customName: "Room", isOn: true),
                RecordFieldSetting(profession: .esthetician, key: "custom-f", customName: "Pillow", isOn: true,
                                   isRequired: true)
            ],
            intake: [], updatedAt: TestClock.now
        )
        let catalog = ProfessionCatalog(localization: "en", status: "needs_review", entries: [])
        func keys(_ service: UUID?) -> [String] {
            TreatmentFormFields.resolve(template: template, professions: [.esthetician], catalog: catalog,
                                        notesName: "Notes", serviceID: service).map(\.key)
        }
        #expect(keys(brow) == ["notes", "custom-a", "custom-b", "custom-c", "custom-d", "custom-e", "custom-f"])
        #expect(keys(UUID()) == ["notes", "custom-b", "custom-c", "custom-d", "custom-e", "custom-f"])

        let fields = TreatmentFormFields.resolve(template: template, professions: [.esthetician], catalog: catalog,
                                                 notesName: "Notes", serviceID: UUID())
        #expect(fields.first { $0.key == "custom-b" }?.isRequired == true)
        // Pressure is needed and shows first; Mood and Music lead the rest; Room folds; Pillow is needed, so it never
        // waits under "More fields".
        let layout = TreatmentFormLayout.split(fields, draft: TreatmentDraft())
        #expect(layout.more.map(\.key) == ["custom-e"])
        #expect(layout.main.contains { $0.key == "custom-f" })
    }

    @Test("A needed field stops finalizing only; it is reported once and clears when answered")
    func missingRequiredIssue() {
        let field = TreatmentFormField(key: "custom-b", name: "Pressure", input: .text, role: .generic,
                                       isRequired: true)
        let notes = TreatmentFormField(key: "notes", name: "Notes", input: .text, role: .notes)
        var draft = TreatmentDraft(values: ["notes": "Calm"])
        let locale = Locale(identifier: "en")
        #expect(TreatmentRecordBuilder.issues(of: draft, fields: [notes, field], locale: locale)
            == [.missingRequired(key: "custom-b")])
        draft.set("Light", for: "custom-b")
        #expect(TreatmentRecordBuilder.issues(of: draft, fields: [notes, field], locale: locale).isEmpty)
    }
}
