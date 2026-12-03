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

    private func subtitle(_ state: AutosaveState, isFinalized: Bool = false, hasStoredDraft: Bool = false) -> String {
        VisitAutosaveText.subtitle(
            state, isFinalized: isFinalized, hasStoredDraft: hasStoredDraft, phoneClock: clock
        )
    }

    @Test("Before anything is written the form says it saves by itself; a draft opened again says it is saved")
    func idle() {
        #expect(subtitle(.idle) == "Saves automatically")
        #expect(subtitle(.idle, hasStoredDraft: true) == "Draft saved")
    }

    @Test("A save says when, on the iPhone's clock, and whether it is the draft or the record")
    func saved() {
        let time = clock.time(moment)
        #expect(subtitle(.saved(moment)).contains("Draft saved at") && subtitle(.saved(moment)).contains(time))
        #expect(subtitle(.saved(moment), isFinalized: true).contains("Record saved at"))
    }

    @Test("A save that did not work says so")
    func failed() {
        #expect(subtitle(.failed) == "Not saved")
        #expect(subtitle(.saving) == "Saving…")
    }
}
