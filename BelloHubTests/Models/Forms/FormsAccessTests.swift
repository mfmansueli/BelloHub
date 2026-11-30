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
        let active = FormsAccess(state: .active(period: .monthly, expiresAt: nil, willRenew: true))
        let grace = FormsAccess(state: .inGracePeriod(period: .yearly, expiresAt: nil))
        for access in [active, grace] {
            #expect(access.canCreate && access.canEdit && access.canSend)
            #expect(!access.opensReadOnly)
        }
    }

    @Test("Without Pro nothing disappears: reading, exporting, previewing and the health form stay open",
          arguments: [SubscriptionState.none, .unknown, .paymentIssue, .revoked])
    func whenProEnds(state: SubscriptionState) {
        let access = FormsAccess(state: state)
        #expect(!access.canCreate && !access.canEdit && !access.canSend)
        #expect(access.canRead && access.canExport && access.canPreview && access.canUseHealthForm)
        #expect(access.opensReadOnly)
    }
}
