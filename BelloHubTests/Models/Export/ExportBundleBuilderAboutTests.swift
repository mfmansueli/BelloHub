//
//  ExportBundleBuilderAboutTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// M2: what she keeps about each client, and her own fields of each visit, in Export all.
@Suite("ExportBundleBuilder, about each client")
struct ExportBundleBuilderAboutTests {
    private let builder = ExportBundleBuilder(
        formatters: Formatters(
            locale: Locale(identifier: "en_US"), timeZone: TimeZone(identifier: "America/Sao_Paulo") ?? .current,
            currencyCode: "BRL"
        ),
        locale: Locale(identifier: "en"), now: formsNow
    )
    private let ana = makeID(500)

    private func makeSnapshot() -> ExportSnapshot {
        var snapshot = ExportSnapshot()
        snapshot.clients = [makeClient(id: ana, name: "Ana Costa")]
        snapshot.customForms = [makeSkinForm()]
        return snapshot
    }

    private func day(_ date: Date) -> String { builder.formatters.shortDate(date) }

    @Test("The note comes first without a date, then each dated line, oldest first, with where it came from")
    func remembered() {
        var snapshot = makeSnapshot()
        let visit = makeRecord(clientID: ana, createdAt: TestClock.days(-20))
        let answer = makeAnswer(reviewedAnswers, clientID: ana)
        snapshot.records = [visit]
        snapshot.formResponses = [answer]
        snapshot.clients[0].importantNote = "Warm water"
        snapshot.clients[0].rememberedLines = [
            RememberedLine(text: "Loves mint", since: TestClock.days(-1)),
            RememberedLine(text: "Mild stinging", since: TestClock.days(-20), recordID: visit.id),
            RememberedLine(text: "Tight skin", since: TestClock.days(-10), responseID: answer.id)
        ]

        let table = builder.rememberedTable(snapshot)

        #expect(table.header == ["Client", "Date", "Note", "Origin"])
        #expect(table.rows == [
            ["Ana Costa", "", "Warm water", ""],
            ["Ana Costa", day(TestClock.days(-20)), "Mild stinging", visit.serviceName],
            ["Ana Costa", day(TestClock.days(-10)), "Tight skin", "Skin follow-up"],
            ["Ana Costa", day(TestClock.days(-1)), "Loves mint", ""]
        ])
    }

    @Test("Every answer kept on the client is there as the app reads it, by the name it had")
    func clientFields() {
        var snapshot = makeSnapshot()
        snapshot.clients[0].fieldEntries = [
            RecordFieldEntry(key: "a", name: "Smokes", kind: .yesNo, value: RecordFieldEntry.no),
            RecordFieldEntry(key: "b", name: "Areas", kind: .multiChoice, value: "Chin\nCheeks"),
            RecordFieldEntry(key: "c", name: "Curl", kind: .number, value: "2.5", unit: "mm")
        ]

        let table = builder.clientFieldsTable(snapshot)

        #expect(table.header == ["Client", "About the client", "Answer"])
        #expect(table.rows == [
            ["Ana Costa", "Smokes", "No"], ["Ana Costa", "Areas", "Chin and Cheeks"], ["Ana Costa", "Curl", "2.5 mm"]
        ])
    }

    @Test("What a field said before and after each change kept from an answer, oldest first")
    func clientFieldChanges() {
        var snapshot = makeSnapshot()
        var answer = makeAnswer(reviewedAnswers, clientID: ana)
        let first = makeFieldEntry(value: "Soap")
        let second = makeFieldEntry(value: "Soap and sunscreen")
        answer.fieldUpdates = [
            FormFieldUpdate(before: first, after: second, at: TestClock.days(-1)),
            FormFieldUpdate(before: nil, after: first, at: TestClock.days(-8))
        ]
        snapshot.formResponses = [answer]

        let table = builder.clientFieldChangesTable(snapshot)

        #expect(table.header == ["Client", "About the client", "Before", "After", "Date", "Form"])
        #expect(table.rows == [
            ["Ana Costa", "Home routine", "", "Soap", day(TestClock.days(-8)), "Skin follow-up"],
            ["Ana Costa", "Home routine", "Soap", "Soap and sunscreen", day(TestClock.days(-1)), "Skin follow-up"]
        ])
    }

    @Test("Her own fields of each visit are there with the day and the service of the visit")
    func recordFields() {
        var snapshot = makeSnapshot()
        var visit = makeRecord(clientID: ana, createdAt: TestClock.days(-20))
        visit.fieldEntries = [makeFieldEntry(name: "Skin today", value: "Dry")]
        snapshot.records = [visit]

        let table = builder.recordFieldsTable(snapshot)

        #expect(table.header == ["Client", "Date", "Service", "After the visit", "Answer"])
        #expect(table.rows == [["Ana Costa", day(TestClock.days(-20)), visit.serviceName, "Skin today", "Dry"]])
    }

    @Test("Her recurring requests are in the clients' file, next to the preferences")
    func recurringRequests() throws {
        var snapshot = makeSnapshot()
        snapshot.clients[0].recurringRequests = ["T zone only", "Quiet room"]
        let table = builder.clientsTable(snapshot)
        let column = try #require(table.header.firstIndex(of: "Recurring requests"))
        #expect(table.rows[0][column] == "T zone only; Quiet room")
        #expect(table.rows[0].count == table.header.count)
    }
}
