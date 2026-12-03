//
//  PhoneMatcherTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("PhoneMatcher")
struct PhoneMatcherTests {
    private let matcher = PhoneMatcher.app

    @Test("However a whole international number is written, it is the same number", arguments: [
        "+5511981234410", "+55 (11) 98123-4410", "tel:+55-11-98123-4410", "\u{2066}+55 11 98123 4410\u{2069}",
        "\u{FF0B}55 11 98123-4410", "+٥٥ ١١ ٩٨١٢٣ ٤٤١٠"
    ])
    func same(text: String) {
        #expect(matcher.isSame(text, "+5511981234410") && matcher.isSame("+5511981234410", text))
        #expect(matcher.canonical(text) == "+5511981234410")
    }

    @Test("Anything else is no number here, and agrees with nothing, not even itself", arguments: [
        "", "11981234410", "5511981234410", "0055 11 98123-4410", "+55 11 98123-4410 ext", "+55 11 98123-4410 x9",
        "+99912345678", "+0123456789", "+55"
    ])
    func noNumber(text: String) {
        #expect(matcher.canonical(text) == nil)
        #expect(!matcher.isSame(text, "+5511981234410") && !matcher.isSame(text, text))
    }

    @Test("Never the same: another number with the same digits at the end, or no number at all")
    func different() {
        #expect(!matcher.isSame("+11981234410", "+5511981234410"))
        #expect(!matcher.isSame("+5511981234410", nil) && !matcher.isSame(nil, nil))
    }

    @Test("A stored number its country refuses now still agrees with itself, with or without the engine")
    func storedNumber() {
        for matcher in [matcher, PhoneMatcher(phones: FakePhoneParsing())] {
            #expect(matcher.isSame("+8109012345678", "+8109012345678"))
        }
        let unchecked = PhoneMatcher(phones: FakePhoneParsing())
        #expect(unchecked.canonical("+55 11 98123-4410") == nil, "not checked, not agreed")
    }
}
