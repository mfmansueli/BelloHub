//
//  PhonePlainEditTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PhonePlainEdit")
struct PhonePlainEditTests {
    private func edit(_ marked: String, _ action: PhoneEditAction, _ replacement: String = "") -> PhoneEditResult {
        let before = PhoneMarkedText(marked)
        return PhonePlainEdit.result(of: PhoneEditRequest(
            text: before.text, start: before.start, end: before.end, replacement: replacement, action: action,
            country: "BR", chosen: false
        ))
    }

    private func marked(_ result: PhoneEditResult) -> PhoneMarkedText {
        PhoneMarkedText(text: result.text, start: result.start, end: result.end)
    }

    @Test("The text changes as in any field and nothing else does", arguments: [
        ("11|", PhoneEditAction.insert, "9", "119|"), ("1|23", .insert, "0", "10|23"),
        ("1|23|4", .paste, "56", "156|4"), ("12|", .backspace, "", "1|"), ("|12", .backspace, "", "|12"),
        ("1|23|4", .backspace, "", "1|4"), ("1|2", .deleteForward, "", "1|"), ("12|", .deleteForward, "", "12|"),
        ("1|23|4", .cut, "ignored", "1|4"), ("12|", .cut, "", "12|"), ("9😀|", .backspace, "", "9|"),
        ("|", .autofill, "+55 11", "+55 11|")
    ])
    func edits(before: String, action: PhoneEditAction, replacement: String, after: String) {
        #expect(marked(edit(before, action, replacement)) == PhoneMarkedText(after))
    }

    @Test("A whole new text keeps its own caret; a position outside the text is brought back in")
    func replaceAll() {
        let request = PhoneEditRequest(
            text: "1", start: 2, end: 2, replacement: "119", action: .replaceAll, country: nil, chosen: true
        )
        #expect(marked(PhonePlainEdit.result(of: request)) == PhoneMarkedText("11|9"))
        var outside = request
        outside.start = 99
        #expect(PhonePlainEdit.result(of: outside).start == 3)
        outside = PhoneEditRequest(
            text: "1", start: -1, end: 50, replacement: "2", action: .insert, country: nil, chosen: true
        )
        #expect(PhonePlainEdit.result(of: outside).text == "2")
    }

    @Test("A text with a plus is international, and the country never changes")
    func country() {
        let result = edit("|", .paste, "+33612345678")
        #expect(result.isInternational && result.country == "BR" && result.callingCode == nil && !result.chosen)
    }

    @Test("A field with no country and no plus goes back to the suggested one")
    func suggested() {
        var request = PhoneEditRequest(
            text: "+", start: 1, end: 1, replacement: "", action: .backspace, country: nil, chosen: false,
            suggested: "BR"
        )
        #expect(PhonePlainEdit.result(of: request).country == "BR")
        request.text = "+1"
        request.start = 2
        request.end = 2
        #expect(PhonePlainEdit.result(of: request).country == nil)
    }
}
