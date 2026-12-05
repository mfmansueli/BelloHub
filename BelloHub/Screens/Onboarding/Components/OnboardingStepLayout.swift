//
//  OnboardingStepLayout.swift
//  BelloHub
//

import SwiftUI

/// The frame every setup step shares: a serif title, one line under it, the step's content and a Continue button in
/// the floating bar, over the content as it scrolls. The mist behind is `OnboardingView`'s.
struct OnboardingStepLayout<Content: View>: View {
    let title: Text
    var subtitle: Text?
    var continueTitle: LocalizedStringKey = "onb.continue"
    var canContinue = true
    var isWorking = false
    var identifier: String
    /// The success seal above the title (Ready).
    var showsSeal = false
    /// One centered line above Continue ("2 chosen"). At the accessibility text sizes it ends the content instead, so
    /// the bar leaves room for the list.
    var status: Text?
    /// The line says why Continue is off.
    var statusNeedsAttention = false
    let onContinue: () -> Void
    @ViewBuilder var content: Content
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.lg) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if showsSeal { SuccessSeal(size: 56).padding(.bottom, Spacing.xs) }
                    title
                        .font(Typography.screenTitle)
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("onboarding.\(identifier).title")
                    if let subtitle {
                        ScreenIntro(subtitle)
                    }
                }
                content
                if dynamicTypeSize.isAccessibilitySize { statusLine }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .environment(\.isOnMist, true)
        }
        // A margin of the visible area, not of the content: the system scrolls a focused field only until its text
        // line clears the Continue bar, which left the lower half of a 52 pt field and its border under the bar.
        // As safe area it moves that line up by the same margin, so the whole field shows above the bar.
        .safeAreaPadding(.bottom, Spacing.lg)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            FloatingDock {
                VStack(spacing: Spacing.sm) {
                    if !dynamicTypeSize.isAccessibilitySize { statusLine }
                    Button(action: onContinue) {
                        Text(continueTitle)
                    }
                    .buttonStyle(.belloPrimary)
                    .buttonLoading(isWorking)
                    .disabled(!canContinue)
                    .accessibilityIdentifier("onboarding.\(identifier).continueButton")
                }
            }
        }
    }

    @ViewBuilder
    private var statusLine: some View {
        if let status {
            status
                .font(statusNeedsAttention ? Typography.footnote.weight(.semibold) : Typography.footnote)
                .foregroundStyle(statusNeedsAttention ? Palette.roseDeepText : Palette.ink2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .contentTransition(.numericText())
                .accessibilityIdentifier("onboarding.\(identifier).status")
        }
    }
}
