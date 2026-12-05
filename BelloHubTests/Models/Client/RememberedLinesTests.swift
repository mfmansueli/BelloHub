//
//  RememberedLinesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RememberedLines")
struct RememberedLinesTests {
    private let day = TestClock.date("2026-12-02 15:00")

    private func makeClient(note: String? = nil, lines: [RememberedLine]? = nil) -> Client {
        Client(name: "Ana Costa", createdAt: TestClock.now, importantNote: note, rememberedLines: lines)
    }

    private func makeLine(_ text: String, recordID: UUID? = nil, daysLater: Int = 0) -> RememberedLine {
        RememberedLine(
            text: text, since: day.addingTimeInterval(TimeInterval(daysLater * 86_400)), recordID: recordID
        )
    }

    @Test("The text kept before lines had dates reads as one line, first, and is never rewritten by a new line")
    func noteStaysAsItIs() {
        let client = makeClient(note: "Warm water\nNo fragrance")
        let added = RememberedLines.adding("Mild stinging", since: day, id: UUID(), to: client)
        #expect(added.importantNote == client.importantNote)
        #expect(RememberedLines.items(of: added).map(\.text) == ["Warm water\nNo fragrance", "Mild stinging"])
        #expect(added.rememberedLines?.first?.since == day)
    }

    @Test("A line keeps the visit it came from and the day it has been true since")
    func lineKnowsItsVisit() {
        let record = UUID()
        let added = RememberedLines.adding("Mild stinging", since: day, recordID: record, id: UUID(), to: makeClient())
        #expect(added.rememberedLines?.map(\.recordID) == [record])
    }

    @Test("What About already says is never added again, in any of its lists, whatever the capitals or accents")
    func nothingTwice() {
        var client = makeClient(note: "Warm water\nNo fragrance", lines: [makeLine("Mild stinging")])
        client.allergies = ["Látex"]
        client.preferences = ["Quiet room"]
        for text in ["no fragrance", "MILD STINGING ", "latex", "quiet room", "  "] {
            #expect(RememberedLines.adding(text, since: day, id: UUID(), to: client) == client, "\(text)")
        }
    }

    @Test("A line is corrected in place and keeps its day; emptied words take it out")
    func corrects() throws {
        let line = makeLine("Mild stinging", recordID: UUID())
        let client = makeClient(note: "Warm water", lines: [line])
        let corrected = RememberedLines.setting(.line(line), to: " Stings a little ", in: client)
        #expect(corrected.rememberedLines?.first?.text == "Stings a little")
        #expect(corrected.rememberedLines?.first?.since == day)
        #expect(corrected.rememberedLines?.first?.recordID == line.recordID)
        let rewritten = RememberedLines.setting(.note("Warm water"), to: "Cold water", in: client)
        #expect(rewritten.importantNote == "Cold water")
        #expect(RememberedLines.setting(.line(line), to: " ", in: client).rememberedLines == nil)
    }

    @Test("Undo puts a removed line back where it was, with its day, and never makes a second one")
    func undoRestores() {
        let lines = [makeLine("One"), makeLine("Two"), makeLine("Three")]
        let client = makeClient(note: "Warm water", lines: lines)
        for item in RememberedLines.items(of: client) {
            let index = RememberedLines.index(of: item, in: client)
            let removed = RememberedLines.removing(item, from: client)
            #expect(removed != client)
            #expect(RememberedLines.restoring(item, at: index, in: removed) == client)
            #expect(RememberedLines.restoring(item, at: index, in: client) == client)
        }
    }

    @Test("Dated lines read oldest first wherever they show, however they were stored; Undo keeps the stored place")
    func oldestFirst() {
        let newer = makeLine("Newer", daysLater: 30)
        let older = makeLine("Older, kept later from an old visit")
        let sameDay = makeLine("Same day as newer", daysLater: 30)
        let client = makeClient(lines: [newer, older, sameDay])
        #expect(RememberedLines.dated(of: client) == [older, newer, sameDay])
        #expect(RememberedLines.items(of: client) == [.line(older), .line(newer), .line(sameDay)])
        #expect(ImportantToKnow(client).lines == [older.text, newer.text, sameDay.text])
        let index = RememberedLines.index(of: .line(older), in: client)
        let removed = RememberedLines.removing(.line(older), from: client)
        #expect(RememberedLines.restoring(.line(older), at: index, in: removed) == client)
    }

    @Test("Importante saber reads the note and then the lines, in her order")
    func importantToKnow() {
        let client = makeClient(note: "Warm water", lines: [makeLine("One"), makeLine("Two")])
        #expect(ImportantToKnow(client).parts == [.note("Warm water"), .note("One"), .note("Two")])
    }
}
