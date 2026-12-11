//
//  HealthAnswerChangesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("HealthAnswerChanges")
struct HealthAnswerChangesTests {
    private func row(_ key: String, _ value: String, answered: Bool = true) -> HealthAnswerSummary.Row {
        HealthAnswerSummary.Row(key: key, name: key.capitalized, value: value, isAnswered: answered)
    }

    @Test("Only answers that differ from the earlier form change; a blank answer now is not a change")
    func changes() {
        let previous = [row("medication", "None"), row("allergies", "Latex"), row("pregnant", "No")]
        let current = [
            row("medication", "Isotretinoin"), row("allergies", "Latex, Salicylic acid"), row("pregnant", "No"),
            row("smoker", "Not answered", answered: false), row("sun", "Daily")
        ]
        let found = HealthAnswerChanges.changes(current: current, previous: previous)
        #expect(found.map(\.key) == ["medication", "allergies", "sun"])
        #expect(found.first?.before == "None" && found.first?.after == "Isotretinoin")
        #expect(found.last?.before == nil, "a question the earlier form did not ask has no before")
    }

    @Test("With no earlier form nothing has changed")
    func firstForm() {
        #expect(HealthAnswerChanges.changes(current: [row("a", "Yes")], previous: nil).isEmpty)
    }

    @Test("Keep on record adds only the allergies the record does not have, ignoring case")
    func missing() {
        #expect(HealthAnswerChanges.missing(["Latex", "Henna"], on: ["latex"]) == ["Henna"])
        #expect(HealthAnswerChanges.missing(["Latex"], on: ["Latex"]).isEmpty)
    }

    @Test("The allergies ticked on the form, without None")
    func allergyNames() {
        let form = makeHealthForm(answers: ["allergies": .choices(["latex", HealthOption.noneKey])])
        #expect(HealthAnswerChanges.allergyNames(in: form, question: nil) == ["latex"])
    }
}
