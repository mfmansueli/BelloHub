//
//  ImportantToKnowTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ImportantToKnow")
struct ImportantToKnowTests {
    private let english = Locale(identifier: "en")

    private func makeImportant(
        allergies: [String] = [], sensitivities: [String] = [], fields: [ImportantToKnow.FieldEntry] = [],
        note: String? = nil
    ) -> ImportantToKnow {
        ImportantToKnow(allergies: allergies, sensitivities: sensitivities, fields: fields, note: note)
    }

    /// The line without the bidi isolates, as a sighted reader sees it.
    private func plain(_ text: String?) -> String? {
        text?.filter { !["\u{2066}", "\u{2068}", "\u{2069}"].contains($0) }
    }

    @Test("Nothing to know is empty and has no line")
    func emptyHasNoLine() {
        let important = makeImportant(allergies: ["  "], note: "   ")
        #expect(important.isEmpty)
        #expect(important.line(in: english) == nil)
        #expect(important.fullLine(in: english) == nil)
    }

    @Test("The card's parts come in order: allergies, sensitivities, her fields, the note")
    func partsOrder() {
        let field = ImportantToKnow.FieldEntry(label: "Skin", value: "Reactive")
        let important = makeImportant(
            allergies: ["Latex"], sensitivities: ["Heat"], fields: [field], note: "Warm water"
        )
        let expected: [ImportantToKnow.Part] = [
            .allergies(["Latex"]), .sensitivities(["Heat"]), .field(field), .note("Warm water")
        ]
        #expect(important.parts == expected)
    }

    @Test("Repeated words and empty entries are dropped, her order kept")
    func cleansLists() {
        let important = makeImportant(allergies: ["Latex", " latex ", "", "Fragrance", "Látex"])
        #expect(important.allergies == ["Latex", "Fragrance"])
    }

    @Test("A field with no value is not shown")
    func emptyFieldDropped() {
        let important = makeImportant(fields: [.init(label: "Skin", value: " "), .init(label: " ", value: "Dry")])
        #expect(important.isEmpty)
    }

    @Test("A short line shows everything, the note included")
    func shortLineShowsAll() {
        let important = makeImportant(allergies: ["Fragrance"], sensitivities: ["Acids"], note: "Warm water")
        #expect(plain(important.line(in: english)) == "Allergies: Fragrance · Sensitive: Acids · Warm water")
    }

    @Test("A long note is left out and counted, the lists stay")
    func longNoteCounted() {
        let note = String(repeating: "Reacts to heat, start with warm water. ", count: 4)
        let important = makeImportant(allergies: ["Fragrance"], note: note)
        #expect(plain(important.line(in: english)) == "Allergies: Fragrance · and 1 more")
        #expect(plain(important.fullLine(in: english))?.contains("Reacts to heat") == true)
    }

    @Test("A long list is cut between its words and the rest counted one by one")
    func longListCut() {
        let names = (1...12).map { "Ingredient number \($0)" }
        let important = makeImportant(allergies: names, sensitivities: ["Heat"])
        let summary = important.summary(in: english)
        guard case .allergies(let shown) = summary.parts.first else {
            Issue.record("allergies first")
            return
        }
        #expect(shown.count < names.count)
        #expect(summary.hidden == names.count - shown.count + 1)
        #expect(plain(important.line(in: english))?.hasSuffix("and \(summary.hidden) more") == true)
    }

    @Test("The first thing always shows, even when longer than the line")
    func firstAlwaysShows() {
        let important = makeImportant(allergies: [String(repeating: "A", count: 200)])
        let summary = important.summary(in: english)
        #expect(summary.parts.count == 1)
        #expect(summary.hidden == 0)
    }

    @Test("Her marked fields read label: value")
    func fieldText() {
        let important = makeImportant(fields: [.init(label: "Skin type", value: "Oily")])
        #expect(plain(important.line(in: english)) == "Skin type: Oily")
    }

    @Test("The bar's alert is only the allergies and sensitivities, whole")
    func alertLine() {
        let field = ImportantToKnow.FieldEntry(label: "Skin", value: "Reactive")
        let important = makeImportant(
            allergies: ["Fragrance", "Latex"], sensitivities: ["Acids"], fields: [field], note: "Warm water"
        )
        #expect(plain(important.alert(in: english)) == "Allergies: Fragrance, Latex · Sensitive: Acids")
        #expect(makeImportant(fields: [field], note: "Warm water").alert(in: english) == nil)
    }

    @Test("Built from a client, it reads the client's own fields")
    func fromClient() {
        let client = Client(
            name: "Marina", createdAt: Date(timeIntervalSince1970: 0), importantNote: "Warm water",
            allergies: ["Latex"], sensitivities: []
        )
        #expect(ImportantToKnow(client).parts == [.allergies(["Latex"]), .note("Warm water")])
    }
}
