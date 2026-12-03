//
//  PhoneShapeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PhoneShape")
struct PhoneShapeTests {
    @Test("The shape of a stored number is what the web and the server say it is")
    func fixtures() throws {
        for row in try PhoneFixtureFile.rows("structure") {
            #expect(PhoneShape.isCanonical(try #require(row.value)) == row.ok, "\(row.id)")
        }
    }

    @Test("Only a plus and 7 to 15 ASCII digits with an assigned code", arguments: [
        ("+5511123", "55"), ("+551112", nil), ("+123456789012345", "1"), ("+1234567890123456", nil),
        ("+999123456789", nil), ("+0123456789", nil), ("5511912345678", nil), ("+55 11 91234 5678", nil),
        ("+80012345678", "800"), ("+٥٥١١٩١٢٣٤٥٦٧٨", nil), ("+5511912345678\n", nil), ("", nil), ("+", nil),
        ("++5511912345678", nil), ("+551191234567\u{301}8", nil), ("\u{2066}+5511912345678", nil)
    ] as [(String, String?)])
    func shapes(text: String, code: String?) {
        #expect(PhoneShape.callingCode(of: text) == code)
        #expect(PhoneShape.isCanonical(text) == (code != nil))
    }

    @Test("No assigned code is the start of another, so a number has one code at most")
    func prefixFree() {
        let codes = PhoneCallingCodes.geographic.union(PhoneCallingCodes.nonGeographic)
        for code in codes {
            #expect(!codes.contains { $0 != code && $0.hasPrefix(code) }, "\(code)")
        }
    }

    @Test("Every number the engine accepts has the shape")
    func engineNumbers() throws {
        for row in try PhoneFixtureFile.rows("identity", "plan") {
            if let e164 = row.e164 { #expect(PhoneShape.isCanonical(e164), "\(row.id)") }
        }
    }
}
