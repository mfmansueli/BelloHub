//
//  PlanWelcomeView.swift
//  BelloHub
//

import SwiftUI

/// The welcome to Pro (D178), once per purchase, over everything: the icon pops in with soft light rays turning behind
/// it and confetti falling behind the words, "You're Pro now", one line, what Pro gives, and Continue. With Reduce
/// Motion it only fades in: no pop, no turning rays, no confetti. VoiceOver starts on the headline; the success haptic
/// plays as it opens.
struct PlanWelcomeView: View {
    let benefits: [PlanBenefit]
    let onContinue: () -> Void

    @State private var hasAppeared = false

    private static let iconSize: CGFloat = 112
    private static let raysDiameter: CGFloat = 360
    private static let heroHeight: CGFloat = 200
    private static let auroraHeight: CGFloat = 380

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                ZStack {
                    LightRays(diameter: Self.raysDiameter)
                    FloatingBrandMark(size: Self.iconSize).popIn()
                }
                .frame(height: Self.heroHeight)
                ProWordmark(font: Typography.emphasis)
                VStack(spacing: Spacing.sm) {
                    Text("plan.welcome.title")
                        .font(Typography.title)
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("plan.welcome.title")
                    Text("plan.welcome.message")
                        .font(Typography.body)
                        .foregroundStyle(Palette.ink2)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                PlanBenefitList(benefits: benefits, showsDetails: true)
                    .padding(.top, Spacing.sm)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.lg)
        }
        .sheetPrimaryAction(
            Text("plan.welcome.continue"), identifier: "plan.welcome.continueButton", action: onContinue
        )
        .background {
            ZStack(alignment: .top) {
                MistBackdrop()
                AuroraBackdrop().frame(height: Self.auroraHeight)
                ConfettiFall()
            }
            .ignoresSafeArea()
        }
        .sensoryFeedback(.success, trigger: hasAppeared)
        .onAppear { hasAppeared = true }
    }
}

#if DEBUG
#Preview {
    PlanWelcomeView(benefits: PlanBenefit.ordered(for: .plan)) {}
}
#endif
