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
        #expect(found.allSatisfy { $0.isEmpty })
        #expect(AboutClientRow.missing(found).count == 6)
        #expect(found.last?.isHighlighted("skin") == true && found.first?.isHighlighted("skin") == false)
    }

    @Test("Allergies, sensitivities and the note stand in Important to know; the rest in What to remember (CV-SO1)")
    func groups() {
        var client = makeListedClient(name: "Ana Costa", importantNote: "Prefers mornings")
        client.allergies = ["Latex"]
        client.sensitivities = ["Heat"]
        client.preferences = ["Quiet music"]
        let skin = RecordFieldEntry(key: "skin", name: "Skin type", kind: .choice, value: "Combination")
        let field = ClientFieldRows.Row(key: "skin", name: "Skin type", setting: nil, entry: skin, switchedOff: nil)
        let shown = AboutClientRow.shown(rows(client, fields: [field]), highlighted: nil)
        let groups = AboutClientRow.grouped(shown)
        #expect(groups.important.map(\.id) == ["allergies", "sensitivities", "note"])
        #expect(groups.remember.map(\.id) == ["preferences", "field.skin"])
    }

    @Test("Only what is filled in shows, with the field she just made; the rest waits in Add")
    func shownAndMissing() {
        var client = makeListedClient(name: "Marina Costa")
        client.preferences = ["Quiet visits"]
        let skin = ClientFieldRows.Row(key: "skin", name: "Skin type", setting: nil, entry: nil, switchedOff: nil)
        let found = rows(client, fields: [skin])
        #expect(AboutClientRow.shown(found, highlighted: nil).map(\.id) == ["preferences"])
        #expect(AboutClientRow.shown(found, highlighted: "skin").map(\.id) == ["preferences", "field.skin"])
        #expect(AboutClientRow.missing(found).map(\.id)
            == ["allergies", "sensitivities", "recurringRequests", "note", "field.skin"])
    }

    @Test("Allergies are one red line, the other lists are chips, and a remembered line keeps its date under it")
    func values() throws {
        var client = makeListedClient(name: "Marina Costa", importantNote: "Warm water")
        client.allergies = ["Latex", "Fragrance"]
        client = RememberedLines.adding(
            "Mild stinging", since: TestClock.days(-30), recordID: UUID(), id: UUID(), to: client
        )
        let found = rows(client)
        guard case .alert("Latex, Fragrance")? = found.first?.value else {
            Issue.record("allergies are not the red line")
            return
        }
        client.sensitivities = ["Mandelic acid"]
        guard case .chips(["Mandelic acid"])? = rows(client).first(where: { $0.id == "sensitivities" })?.value else {
            Issue.record("a list is not chips")
            return
        }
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
        #expect(lines(kept).first?.text == "Combination" && kept.source != nil && !kept.isOff)
        let old = try #require(rows(client, fields: [switchedOff]).last)
        #expect(old.isOff && old.source == nil && lines(old).first?.text == "Combination")
    }
}
