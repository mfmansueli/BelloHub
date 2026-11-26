//
//  TreatmentCloseRuleTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("TreatmentCloseRule")
struct TreatmentCloseRuleTests {
    private let moment = Date(timeIntervalSince1970: 1_790_000_000)

    @Test("A finalized record whose last change failed asks before closing (WORK-10)")
    func finalizedFailed() {
        #expect(TreatmentCloseRule.decide(isDraft: false, autosave: .failed) == .askAboutUnsavedChange)
    }

    @Test("A draft whose last change failed asks about the change, not about keeping a draft that is behind")
    func draftFailed() {
        #expect(TreatmentCloseRule.decide(isDraft: true, autosave: .failed) == .askAboutUnsavedChange)
    }

    @Test("A first save that failed, with nothing stored yet, also asks")
    func nothingStoredFailed() {
        #expect(TreatmentCloseRule.decide(isDraft: nil, autosave: .failed) == .askAboutUnsavedChange)
    }

    @Test("A stored draft asks to keep or delete it")
    func draftSaved() {
        #expect(TreatmentCloseRule.decide(isDraft: true, autosave: .saved(moment)) == .askAboutDraft)
    }

    @Test("A saved finalized record and an empty form close at once")
    func closes() {
        #expect(TreatmentCloseRule.decide(isDraft: false, autosave: .saved(moment)) == .close)
        #expect(TreatmentCloseRule.decide(isDraft: nil, autosave: .idle) == .close)
    }
}
