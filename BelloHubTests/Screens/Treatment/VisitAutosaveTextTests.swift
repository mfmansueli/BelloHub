//
//  VisitAutosaveTextTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("VisitAutosaveText")
struct VisitAutosaveTextTests {
    private let clock = Formatters(locale: Locale(identifier: "en_GB"), timeZone: .gmt, currencyCode: "GBP")
    private let moment = Date(timeIntervalSince1970: 1_790_000_000)

    @Test("A save says when, on the iPhone's clock, and whether it is the draft or the record")
    func saved() {
        let time = clock.time(moment)
        let draft = VisitAutosaveText.saved(at: moment, isFinalized: false, phoneClock: clock)
        #expect(draft.contains("Draft saved at") && draft.contains(time))
        #expect(VisitAutosaveText.saved(at: moment, isFinalized: true, phoneClock: clock).contains("Record saved at"))
    }
}
