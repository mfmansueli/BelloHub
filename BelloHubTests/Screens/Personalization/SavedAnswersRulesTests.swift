//
//  SavedAnswersRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Respostas salvas" (D130): which lists show in which group, and how many records or clients use each answer.
@Suite("SavedAnswers rules")
struct SavedAnswersRulesTests {
    private func makeTemplate() -> RecordTemplate {
        RecordTemplate(fields: [
            RecordFieldSetting(profession: .esthetician, key: "est.skin", isOn: true),
            RecordFieldSetting(
                profession: .esthetician, key: "custom-feel", customName: "Feeling", isOn: true, kind: .choice,
                options: ["Calm", "Tense"]
            ),
            RecordFieldSetting(
                profession: .esthetician, key: "custom-depth", customName: "Depth", isOn: true, kind: .number
            ),
            RecordFieldSetting(
                profession: .esthetician, key: "custom-type", customName: "Skin type", isOn: true, kind: .multiChoice,
                options: ["Dry", "Oily"], place: .client
            )
        ], intake: [], updatedAt: TestClock.now)
    }

    @Test("Visit lists: fields with answers (a written one only once it offers some), then the visit's word lists")
    func visitLists() {
        let lists = SavedAnswerGroups.lists(
            in: .visit, template: makeTemplate(), professions: [.esthetician],
            answersOf: { $0.key == "est.skin" ? ["Dry"] : $0.options }
        )
        #expect(lists == [
            .field(profession: .esthetician, key: "est.skin"), .field(profession: .esthetician, key: "custom-feel"),
            .saved(.technique), .saved(.reaction), .saved(.aftercare)
        ])
        let withoutAnswers = SavedAnswerGroups.lists(
            in: .visit, template: makeTemplate(), professions: [.esthetician], answersOf: { $0.options }
        )
        #expect(!withoutAnswers.contains(.field(profession: .esthetician, key: "est.skin")))
    }

    @Test("Client lists: her client fields with answers, then allergies, sensitivities, preferences and requests")
    func clientLists() {
        let lists = SavedAnswerGroups.lists(
            in: .client, template: makeTemplate(), professions: [.esthetician], answersOf: { $0.options }
        )
        #expect(lists == [
            .field(profession: .esthetician, key: "custom-type"), .saved(.allergy), .saved(.sensitivity),
            .saved(.preference), .saved(.recurringRequest)
        ])
        #expect(SavedAnswerList.saved(.allergy).countsClients)
        #expect(!SavedAnswerList.saved(.technique).countsClients)
    }

    @Test("An answer counts where it is a whole item of what was written, ignoring case")
    func countsWholeItems() {
        let records = [
            makeRecord(technique: "Vitamin C, niacinamide"), makeRecord(technique: "Niacinamide 10%"),
            makeRecord(technique: nil)
        ]
        let counts = AnswerUsage.counts(
            of: ["Niacinamide", "Vitamin C", "Retinol"], in: .saved(.technique), records: records, clients: []
        )
        #expect(counts == ["Niacinamide": 1, "Vitamin C": 1, "Retinol": 0])
    }

    @Test("A field's answers count in the records' entries for that field; client lists count clients")
    func countsFieldsAndClients() {
        var record = makeRecord()
        record.fieldEntries = [
            RecordFieldEntry(key: "custom-feel", name: "Feeling", kind: .choice, value: "Calm", unit: nil)
        ]
        let fieldCounts = AnswerUsage.counts(
            of: ["Calm", "Tense"], in: .field(profession: .esthetician, key: "custom-feel"), records: [record],
            clients: []
        )
        #expect(fieldCounts == ["Calm": 1, "Tense": 0])

        var client = makeClient()
        client.allergies = ["Latex", "Nuts"]
        let clientCounts = AnswerUsage.counts(of: ["latex"], in: .saved(.allergy), records: [], clients: [client])
        #expect(clientCounts == ["latex": 1])
    }

    @Test("Items split on lines, commas, semicolons and middle dots")
    func items() {
        #expect(AnswerUsage.items(of: "A\nB, C; D · E") == ["A", "B", "C", "D", "E"])
    }
}
