//
//  AboutClientRowTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AboutClientRow")
struct AboutClientRowTests {
    private let locale = Locale(identifier: "en_US")
    private var formatters: Formatters { Formatters(locale: locale, timeZone: .gmt, currencyCode: "USD") }

    private func rows(
        _ client: Client, fields: [ClientFieldRows.Row] = [], sources: [String: Date] = [:]
    ) -> [AboutClientRow] {
        AboutClientRow.rows(
            client: client, fields: fields, fieldSources: sources, formatters: formatters, locale: locale
        )
    }

    private func lines(_ row: AboutClientRow?) -> [AboutClientRow.Line] {
        if case .lines(let lines)? = row?.value { lines } else { [] }
    }

    @Test("Every list, the note and her fields have a row; one with nothing says the step that fills it")
    func everyRow() {
        let skin = ClientFieldRows.Row(key: "skin", name: "Skin type", setting: nil, entry: nil, switchedOff: nil)
        let found = rows(makeListedClient(name: "Renata Alves"), fields: [skin])
        #expect(found.map(\.id)
            == ["allergies", "sensitivities", "preferences", "recurringRequests", "note", "field.skin"])
        #expect(found.allSatisfy { lines($0).isEmpty && $0.hint == nil })
        #expect(found.last?.words == ["Fill in"] && found.first?.words == ["Add"])
        #expect(found.last?.isHighlighted("skin") == true && found.first?.isHighlighted("skin") == false)
    }

    @Test("A list reads as plain words, and a remembered line keeps its date under it")
    func values() throws {
        var client = makeListedClient(name: "Marina Costa", importantNote: "Warm water")
        client.allergies = ["Latex", "Fragrance"]
        client = RememberedLines.adding(
            "Mild stinging", since: TestClock.days(-30), recordID: UUID(), id: UUID(), to: client
        )
        let found = rows(client)
        #expect(lines(found.first).map(\.text) == ["Latex, Fragrance"])
        let note = lines(found.first { $0.id == "note" })
        #expect(note.map(\.text) == ["Warm water", "Mild stinging"])
        #expect(note.first?.notes.isEmpty == true && note.last?.notes.count == 1)
    }

    @Test("A field from an answer says since when; a field switched off says so and opens the field")
    func fields() throws {
        let entry = RecordFieldEntry(key: "skin", name: "Skin type", kind: .choice, value: "Combination")
        let off = RecordFieldSetting(profession: .esthetician, key: "skin", customName: "Skin type", isOn: false)
        let on = ClientFieldRows.Row(key: "skin", name: "Skin type", setting: nil, entry: entry, switchedOff: nil)
        let switchedOff = ClientFieldRows.Row(
            key: "skin", name: "Skin type", setting: nil, entry: entry, switchedOff: off
        )
        let client = makeListedClient(name: "Marina Costa")
        let kept = try #require(rows(client, fields: [on], sources: ["skin": TestClock.days(-1)]).last)
        #expect(lines(kept).first?.text == "Combination" && lines(kept).first?.notes.count == 1 && !kept.isOff)
        let old = try #require(rows(client, fields: [switchedOff]).last)
        #expect(old.isOff && lines(old).first?.notes == ["Field turned off"])
    }
}
