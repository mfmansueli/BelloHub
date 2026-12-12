//
//  SubscriptionTestingAccessTests.swift
//  BelloHubTests
//

#if DEBUG
@testable import BelloHub
import Testing

@MainActor
@Suite("Development Pro access")
struct SubscriptionTestingAccessTests {
    @Test("Development Pro must be explicitly requested at launch")
    func launchFlag() {
        #expect(!LaunchOptions(arguments: []).enablesProTesting)
        #expect(LaunchOptions(arguments: ["-devProTesting"]).enablesProTesting)
        #expect(!LaunchOptions(arguments: ["-uiPlan", "active"]).enablesProTesting)
    }

    @Test("Testing access unlocks real forms without changing the verified state or snapshot")
    func formsAccessWithoutPurchase() async throws {
        let provider = FakeSubscriptionProvider()
        let store = FakeSubscriptionSnapshotStore()
        let subscription = makeSubscriptionService(provider: provider, store: store)
        let vault = VaultService(repository: InMemoryClientRecordRepository())
        let forms = FormsService(vault: vault, subscription: subscription)
        await subscription.refreshState()
        let verifiedSnapshot = store.snapshot
        #expect(!forms.currentAccess.canCreate)

        subscription.setProTestingEnabled(true)
        #expect(subscription.hasActivePlan)
        #expect(subscription.knowsPlan)
        #expect(subscription.state == .none)
        #expect(forms.currentAccess.canCreate)
        #expect(forms.currentAccess.canSend)
        _ = try await forms.save(makeSkinForm())

        await subscription.refreshState()
        #expect(subscription.hasActivePlan)
        #expect(store.snapshot == verifiedSnapshot)
        #expect(provider.purchases.isEmpty)
        #expect(try await subscription.restorePurchases() == .nothingToRestore)

        subscription.setProTestingEnabled(false)
        #expect(!forms.currentAccess.canEdit)
        #expect(!forms.currentAccess.canSend)
        try await forms.load()
        #expect(forms.forms.count == 1)
        #expect(forms.currentAccess.canCreate)
    }

    @Test("Testing access is off on a fresh service and disabling it preserves a purchased plan")
    func noPersistentOverride() async {
        let subscription = makeSubscriptionService(provider: FakeSubscriptionProvider(
            state: .active(period: .yearly, expiresAt: TestClock.days(30), willRenew: true)
        ))
        #expect(!subscription.isProTestingEnabled)
        subscription.setProTestingEnabled(true)
        await subscription.refreshState()
        let verified = subscription.state
        subscription.setProTestingEnabled(false)
        #expect(subscription.hasActivePlan)
        #expect(subscription.state == verified)
        #expect(!makeSubscriptionService().isProTestingEnabled)
    }
}
#endif
