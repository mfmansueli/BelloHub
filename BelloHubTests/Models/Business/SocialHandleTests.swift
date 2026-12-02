//
//  SocialHandleTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("SocialHandle")
struct SocialHandleTests {
    @Test("With or without @, with spaces or not, it is one @ and the name", arguments: [
        ("studiomarina", "@studiomarina"), ("@studiomarina", "@studiomarina"), ("  @@studio marina ", "@studiomarina"),
        ("＠studio", "@studio"), ("\u{2066}@studio\u{2069}", "@studio"), ("Studio.Marina_10-", "@Studio.Marina_10-"),
        ("استوديو", "@استوديو"), ("açaí", "@açaí"), ("स्टूडियो", "@स्टूडियो")
    ])
    func normalized(text: String, expected: String) {
        #expect(SocialHandle.normalized(text) == expected)
        #expect(SocialHandle.issue(text) == nil)
        #expect(SocialHandle.normalized(expected) == expected, "a stored one stays as it is")
    }

    @Test("Nothing, or a lone @, is no handle and no mistake", arguments: ["", "   ", "@", " @ "])
    func empty(text: String) {
        #expect(SocialHandle.normalized(text) == nil && SocialHandle.issue(text) == nil)
    }

    @Test("A link, an emoji or only dots is said, and never kept", arguments: [
        "instagram.com/studio", "studio✨", "1️⃣studio", "a@b", "...", "studio!"
    ])
    func characters(text: String) {
        #expect(SocialHandle.issue(text) == .characters)
        #expect(SocialHandle.normalized(text) == nil)
    }

    @Test("Thirty characters fit, one more does not; the @ does not count")
    func length() {
        let longest = String(repeating: "a", count: 30)
        #expect(SocialHandle.normalized("@" + longest) == "@" + longest)
        #expect(SocialHandle.issue(longest + "a") == .tooLong)
        #expect(SocialHandle.normalized(longest + "a") == nil)
    }
}
