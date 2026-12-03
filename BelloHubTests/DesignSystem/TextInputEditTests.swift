//
//  TextInputEditTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("TextInputEdit")
struct TextInputEditTests {
    private static let text = "(11) 91234-5678"

    private func read(
        _ ranges: [NSRange], _ replacement: String, selection: NSRange, in text: String = text, isCut: Bool = false
    ) -> TextInputEdit {
        TextInputEdit.reading(
            ranges: ranges, replacement: replacement, in: text, selection: selection, isCut: isCut
        )
    }

    private func range(_ location: Int, _ length: Int = 0) -> NSRange { NSRange(location: location, length: length) }

    @Test("One character is a key; more at once is a paste")
    func insert() {
        #expect(read([range(3)], "9", selection: range(3)).kind == .insert)
        #expect(read([range(0, 15)], "+33 6", selection: range(0, 15)).kind == .paste)
        #expect(read([range(0)], "é", selection: range(0)).kind == .insert, "one character of two units")
    }

    @Test("With nothing selected the place tells Backspace from Delete, and the caret is given, not the range")
    func deletes() {
        #expect(read([range(4, 1)], "", selection: range(5))
            == TextInputEdit(kind: .backspace, selection: range(5), replacement: ""))
        #expect(read([range(5, 1)], "", selection: range(5))
            == TextInputEdit(kind: .deleteForward, selection: range(5), replacement: ""))
        let emoji = "1👩🏽2"
        #expect(read([range(1, 4)], "", selection: range(5), in: emoji).kind == .backspace, "one character")
    }

    @Test("A selection goes with Backspace, a word goes whole, and Cut is neither")
    func selections() {
        #expect(read([range(5, 4)], "", selection: range(5, 4)).kind == .backspace)
        #expect(read([range(5, 5)], "", selection: range(10))
            == TextInputEdit(kind: .remove, selection: range(5, 5), replacement: ""))
        #expect(read([range(4, 1)], "", selection: range(4, 1), isCut: true).kind == .remove)
    }

    @Test("Several ranges go together and the new text takes the first's place")
    func severalRanges() {
        let edit = read([range(5, 5), range(1, 2)], "7", selection: range(1, 9))
        #expect(edit == TextInputEdit(kind: .replaceAll, selection: range(2), replacement: "(7) -5678"))
    }
}
