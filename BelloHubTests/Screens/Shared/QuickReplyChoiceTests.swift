//
//  QuickReplyChoiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("QuickReplyChoice")
struct QuickReplyChoiceTests {
    private func makeReply(_ title: String, position: Int, id: UUID = UUID()) -> QuickReply {
        QuickReply(
            id: id, builtInKey: nil, title: title, text: "Hi {name}!", position: position,
            updatedAt: Date(timeIntervalSince1970: 0)
        )
    }

    @Test("A short message reads on one line, its words in curly braces as written")
    func shortPreview() {
        #expect(QuickReplyChoice.preview("Hi {name}!\n\nSee you   at {time}.") == "Hi {name}! See you at {time}.")
    }

    @Test("A long message is cut with an ellipsis at the preview length")
    func longPreview() {
        let text = String(repeating: "word ", count: 40)
        let preview = QuickReplyChoice.preview(text)

        #expect(preview.hasSuffix("…"))
        #expect(preview.count <= QuickReplyChoice.previewLength + 1)
        #expect(!preview.dropLast().hasSuffix(" "))
    }

    @Test("A message exactly at the length is not cut")
    func exactPreview() {
        let text = String(repeating: "a", count: QuickReplyChoice.previewLength)
        #expect(QuickReplyChoice.preview(text) == text)
    }

    @Test("The reply that was not there before the editor opened is the new one")
    func findsNewReply() {
        let old = makeReply("Confirm", position: 0)
        let added = makeReply("Thank you", position: 1)

        #expect(QuickReplyChoice.newReply(in: [old, added], before: [old.id]) == added)
    }

    @Test("No new reply when she closed the editor without saving")
    func noNewReply() {
        let old = makeReply("Confirm", position: 0)
        #expect(QuickReplyChoice.newReply(in: [old], before: [old.id]) == nil)
    }

    @Test("Of several new replies the last in her order is chosen")
    func lastNewReply() {
        let first = makeReply("One", position: 3)
        let second = makeReply("Two", position: 4)
        #expect(QuickReplyChoice.newReply(in: [second, first], before: []) == second)
    }
}
