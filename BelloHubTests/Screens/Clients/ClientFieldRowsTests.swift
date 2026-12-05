//
//  ClientFieldRowsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientFieldRows")
struct ClientFieldRowsTests {
    private let profession = ProfessionID.esthetician

    private func makeSetting(
        _ key: String, name: String, isOn: Bool = true, place: RecordFieldPlace = .client, important: Bool = false
    ) -> RecordFieldSetting {
        RecordFieldSetting(profession: profession, key: key, customName: name, isOn: isOn, place: place,
                           showsInImportant: important)
    }

    private func makeTemplate(_ fields: [RecordFieldSetting]) -> RecordTemplate {
        RecordTemplate(fields: fields, intake: [], updatedAt: TestClock.now)
    }

    private func makeEntry(_ key: String, _ value: String) -> RecordFieldEntry {
        RecordFieldEntry(key: key, name: "Saved \(key)", kind: .text, value: value)
    }

    @Test("Her client fields switched on show in her order, each with this client's answer or none")
    func rowsFollowTheTemplate() {
        let template = makeTemplate([
            makeSetting("skin", name: "Skin type"), makeSetting("visitField", name: "Visit", place: .visit),
            makeSetting("off", name: "Off", isOn: false), makeSetting("routine", name: "Home routine")
        ])
        let client = Client(name: "Ana", createdAt: TestClock.now, fieldEntries: [makeEntry("routine", "Sunscreen")])
        let rows = ClientFieldRows.rows(client: client, template: template, professions: [profession])
        #expect(rows.map(\.key) == ["skin", "routine"])
        #expect(rows[0].entry == nil)
        #expect(rows[1].entry?.value == "Sunscreen")
    }

    @Test("An answer whose field was switched off or deleted still reads, with its saved name")
    func orphanAnswerStays() {
        let client = Client(name: "Ana", createdAt: TestClock.now, fieldEntries: [makeEntry("gone", "Kept")])
        let rows = ClientFieldRows.rows(client: client, template: makeTemplate([]), professions: [profession])
        #expect(rows.map(\.name) == ["Saved gone"])
        #expect(rows.first?.setting == nil)
    }

    @Test("An answer whose field is switched off stays readable, knows its field and is not important any more (8P)")
    func switchedOffAnswerStays() {
        let template = makeTemplate([makeSetting("skin", name: "Skin type", isOn: false, important: true)])
        let client = Client(name: "Ana", createdAt: TestClock.now, fieldEntries: [makeEntry("skin", "Mixed")])
        let rows = ClientFieldRows.rows(client: client, template: template, professions: [profession])
        #expect(rows.map(\.name) == ["Skin type"])
        #expect(rows.first?.entry?.value == "Mixed")
        #expect(rows.first?.setting == nil && rows.first?.switchedOff?.key == "skin")
        #expect(ImportantClientFields.entries(client: client, template: template, professions: [profession]).isEmpty)
    }

    @Test("Importante saber has only her marked fields with an answer")
    func important() {
        let template = makeTemplate([
            makeSetting("a", name: "Marked", important: true), makeSetting("b", name: "Marked empty", important: true),
            makeSetting("c", name: "Not marked")
        ])
        let client = Client(name: "Ana", createdAt: TestClock.now,
                            fieldEntries: [makeEntry("a", "Yes"), makeEntry("b", " "), makeEntry("c", "x")])
        let important = ImportantClientFields.entries(client: client, template: template, professions: [profession])
        #expect(important.map(\.label) == ["Marked"])
    }

    @Test("A choice field is filled with its options, and the answer keeps the field's kind and unit")
    func formFieldAndEntry() {
        var setting = makeSetting("area", name: "Area")
        setting.kind = .multiChoice
        setting.options = ["Cheeks", "Forehead"]
        let row = ClientFieldRows.Row(key: "area", name: "Area", setting: setting, entry: nil)
        #expect(ClientFieldRows.formField(for: row).input == .multiChoice(["Cheeks", "Forehead"]))
        let entry = ClientFieldRows.entry(for: row, value: " Cheeks ")
        #expect(entry.kind == .multiChoice)
        #expect(entry.value == "Cheeks")
    }

    @Test("Writing an answer replaces the old one in place, and an empty answer removes it")
    func updating() {
        let entries = [makeEntry("a", "1"), makeEntry("b", "2")]
        #expect(ClientFieldRows.updating(entries, with: makeEntry("a", "3")).map(\.value) == ["3", "2"])
        #expect(ClientFieldRows.updating(entries, with: makeEntry("a", "")).map(\.key) == ["b"])
        #expect(ClientFieldRows.updating(nil, with: makeEntry("c", "x")).map(\.key) == ["c"])
    }
}
