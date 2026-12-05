//
//  PhoneFormatterTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PhoneFormatter")
struct PhoneFormatterTests {
    private let formatter = PhoneFormatter(phones: JSPhoneEngine.shared)

    @Test("Brazilian mobile and landline numbers use their own patterns")
    func brazil() {
        #expect(formatter.international("+5511912345678") == "+55 11 91234 5678")
        #expect(formatter.international("+552123456789") == "+55 21 2345 6789")
        #expect(formatter.national("+5511912345678") == "(11) 91234-5678")
        #expect(formatter.national("+552123456789") == "(21) 2345-6789")
    }

    @Test("Numbers are grouped as people in their country write them, in every country", arguments: [
        ("+351912345678", "+351 912 345 678"),
        ("+34612345678", "+34 612 34 56 78"),
        ("+393123456789", "+39 312 345 6789"),
        ("+33612345678", "+33 6 12 34 56 78"),
        ("+4915123456789", "+49 1512 3456789"),
        ("+447700900123", "+44 7700 900123"),
        ("+353831234567", "+353 83 123 4567"),
        ("+14155552671", "+1 415 555 2671"),
        ("+31612345678", "+31 6 12345678")
    ])
    func international(e164: String, expected: String) {
        #expect(formatter.international(e164) == expected)
    }

    @Test("A stored number that is valid nowhere keeps its code and its digits")
    func oddLength() {
        #expect(formatter.national("+55119123456789") == "119123456789")
        #expect(formatter.international("+5511123") == "+55 11123")
    }

    @Test("What is not a whole stored number stays as it is", arguments: [
        "", "+", "+99912345678", "+0123456789", "11 91234-5678", "+55 11 ramal 9", "+55119123456789012"
    ])
    func notANumber(text: String) {
        #expect(formatter.international(text) == text && formatter.national(text) == text)
    }

    @Test("On screen a stored number is grouped, left to right; what is not a whole number stays as typed", arguments: [
        ("+5511981234410", "+55 11 98123 4410"), ("+351912345678", "+351 912 345 678"),
        ("11 98123", "11 98123"), ("+55 (11) 98123-4410", "+55 (11) 98123-4410"), ("", "")
    ])
    func shown(number: String, expected: String) {
        #expect(PhoneFormatter.shown(number) == BidiIsolate.wrapLeftToRight(expected))
        #expect(PhoneFormatter.plain(number) == expected, "the text to copy has no hidden marks")
    }

    @Test("What is shown and what is copied are read back as the same number")
    func roundTrip() throws {
        let normalizer = PhoneNormalizer(phones: JSPhoneEngine.shared)
        for e164 in ["+5511912345678", "+33612345678", "+14155552671", "+966512345678"] {
            #expect(normalizer.normalize(PhoneFormatter.shown(e164), country: "BR") == .success(e164))
            #expect(normalizer.normalize(PhoneFormatter.plain(e164), country: "DE") == .success(e164))
        }
    }

    @Test("A number is asked of the engine once, and an engine that did not answer is asked again")
    func cache() {
        let counting = CountingPhones()
        let formatter = PhoneFormatter(phones: counting)

        #expect(formatter.international("+5511912345678") == "+55 119 123 456 78", "no engine yet")
        counting.isReady = true
        for _ in 0..<3 { #expect(formatter.international("+5511912345678") == "shown") }
        #expect(formatter.national("+5511912345678") == "national")
        #expect(counting.asked == 2)
        for index in 0..<1_200 { _ = formatter.international("+551191234\(1_000 + index)") }
        #expect(formatter.international("+5511912345678") == "shown", "the cache started again and still answers")
    }
}
