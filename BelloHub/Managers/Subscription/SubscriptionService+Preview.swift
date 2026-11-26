//
//  SubscriptionService+Preview.swift
//  BelloHub
//

#if DEBUG
extension SubscriptionService {
    /// A service with a scripted store and a snapshot that does not outlive the process, for UI-test launches
    /// (`-uiPlan`) and `#Preview` blocks: it never opens a payment sheet.
    static func preview(hasPlan: Bool = false) -> SubscriptionService {
        preview(scenario: hasPlan ? "active" : nil)
    }

    /// `scenario` is a `UITestSubscriptionProvider.Scenario` name (`active`, `pending`, `grace`,
    /// `paymentIssue`, `revoked`); anything else is no plan.
    static func preview(scenario: String?) -> SubscriptionService {
        SubscriptionService(
            provider: UITestSubscriptionProvider(
                scenario: scenario.flatMap(UITestSubscriptionProvider.Scenario.init(rawValue:)) ?? .noPlan
            ),
            verifier: DeviceSubscriptionVerifier(store: EphemeralSubscriptionSnapshotStore())
        )
    }
}
#endif
