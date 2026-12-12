//
//  FormsAccessTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormsAccess")
struct FormsAccessTests {
    @Test("Creating, editing and sending her forms need an active plan or its grace period")
    func proRights() {
        let access = FormsAccess(hasPro: true)
        #expect(access.canCreate && access.canEdit && access.canSend)
    }

    @Test("Without Pro, or before the plan is read, she cannot create, edit or send", arguments: [false, true])
    func withoutPro(isKnown: Bool) {
        let access = FormsAccess(hasPro: false, isKnown: isKnown)
        #expect(!access.canCreate && !access.canEdit && !access.canSend)
    }
}
