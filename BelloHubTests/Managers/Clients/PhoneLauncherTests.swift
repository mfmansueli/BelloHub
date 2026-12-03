//
//  PhoneLauncherTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PhoneLauncher")
struct PhoneLauncherTests {
    @Test("A stored number becomes a tel link to exactly that number")
    func telLink() {
        #expect(PhoneLauncher.telURL(forE164: "+5511981234410")?.absoluteString == "tel:+5511981234410")
        #expect(PhoneLauncher.telURL(forE164: "+14155552671")?.absoluteString == "tel:+14155552671")
        #expect(PhoneLauncher.telURL(forE164: "+8109012345678")?.absoluteString == "tel:+8109012345678", "an old one")
    }

    @Test("Anything that is not an international number never reaches the system", arguments: [
        "", "11981234410", "+55", "+1234567890123456", "tel:+5511981234410", "+55 11 abc",
        "+1 (415) 555-2671", "+0123456789", "+99912345678", "+5511981234410x9", "+5511981234410,9", "+٩٦٦٥٠١٢٣٤٥٦٧"
    ])
    func refusesWhatIsNotANumber(input: String) {
        #expect(PhoneLauncher.telURL(forE164: input) == nil)
    }
}
