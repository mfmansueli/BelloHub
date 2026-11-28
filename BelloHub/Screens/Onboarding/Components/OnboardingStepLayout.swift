//
//  OnboardingStepLayout.swift
//  BelloHub
//

import SwiftUI

/// The frame every setup step shares: a serif title, one line under it, the step's content and a Continue button that
/// stays at the bottom while the content scrolls.
struct OnboardingStepLayout<Content: View>: View {
    let title: Text
    var subtitle: Text?
    var continueTitle: LocalizedStringKey = "onb.continue"
    var canContinue = true
    var isWorking = false
    var identifier: String
    /// The success seal above the title (Ready).
    var showsSeal = false
    let onContinue: () -> Void
    @ViewBuilder var content: Content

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
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
        }
        // A margin of the visible area, not of the content: the system scrolls a focused field only until its text
        // line clears the Continue bar, which left the lower half of a 52 pt field and its border under the bar.
        // As safe area it moves that line up by the same margin, so the whole field shows above the bar.
        .safeAreaPadding(.bottom, Spacing.lg)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            Button(action: onContinue) {
                Text(continueTitle)
            }
            .buttonStyle(.belloPrimary)
            .buttonLoading(isWorking)
            .disabled(!canContinue)
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
            .background(Palette.bg)
            .accessibilityIdentifier("onboarding.\(identifier).continueButton")
            .motionBar()
        }
    }
}
