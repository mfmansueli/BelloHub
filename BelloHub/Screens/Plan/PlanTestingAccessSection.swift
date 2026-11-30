//
//  PlanTestingAccessSection.swift
//  BelloHub
//

#if DEBUG
import SwiftUI

/// The owner's development build can test real forms with the real signed-in vault and server. Unlike a UI-test
/// subscription provider, this changes access only: StoreKit, its snapshot and its purchase state stay genuine.
struct PlanTestingAccessSection: View {
    @Environment(SubscriptionService.self) private var subscription
    @Environment(\.locale) private var locale

    private var isShown: Bool {
        !LaunchOptions.current.isUITesting || LaunchOptions.current.showsTestReset
    }

    var body: some View {
        if isShown {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("plan.testing.title").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                ToggleRow(
                    title: LocalizedStringResource("plan.testing.pro").resolved(in: locale),
                    subtitle: LocalizedStringResource("plan.testing.proHint").resolved(in: locale),
                    isOn: Binding(
                        get: { subscription.isProTestingEnabled },
                        set: { subscription.setProTestingEnabled($0) }
                    ), identifier: "plan.testing.proToggle"
                )
                .belloCard()
                Text("plan.testing.resetOnSignOut").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
            .accessibilityElement(children: .contain)
        }
    }
}
#endif
