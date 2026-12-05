//
//  OnboardingView.swift
//  BelloHub
//

import SwiftUI

/// The workspace setup: a back button and a progress bar on top, the current step below. The steps are separate
/// views (`Steps/`); this one only moves between them. It sits on a `NavigationStack` whose bar stays hidden, so the
/// setup looks the same, only so a choice row can push its list (the country, D108) with the system bar and Back.
struct OnboardingView: View {
    @State private var viewModel: OnboardingViewModel
    @Environment(\.motionPolicy) private var policy
    /// Back on About you signs her out: asked first (ENTRY-07).
    @State private var confirmsLeave = false
    let onExit: () -> Void

    init(viewModel: OnboardingViewModel, onExit: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onExit = onExit
    }

    var body: some View {
        NavigationStack {
            steps.toolbar(.hidden, for: .navigationBar)
        }
    }

    private var steps: some View {
        VStack(spacing: 0) {
            header
            stepView
                .id(viewModel.step)
                .transition(transition)
        }
        // One mist behind every step: it stays where it is while the steps slide over it.
        .background { MistBackdrop() }
        .animation(policy.allowsFade ? Motion.ease(Motion.Duration.fade) : nil, value: viewModel.step)
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: Spacing.sm) {
            // The system's round glass back button, as a navigation bar draws it (the bar itself is hidden so the
            // progress can sit beside it); the glyph frame plus the glass padding keeps the 44 pt target.
            Button(action: back) {
                Image(icon: .back)
                    .iconFont(17, weight: .semibold)
                    .foregroundStyle(Palette.ink)
                    .frame(width: Spacing.lg, height: Spacing.lg)
                    .flipsForRightToLeftLayoutDirection(true)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .controlSize(.large)
            .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
            .accessibilityLabel(Text("common.back"))
            .accessibilityShowsLargeContentViewer()
            .accessibilityIdentifier("onboarding.backButton")
            .anchoredConfirmation(
                Text(viewModel.signInMethod == .apple ? "onb.leave.apple.title" : "onb.leave.phone.title"),
                isPresented: $confirmsLeave
            ) {
                Button(role: .destructive, action: onExit) { Text("more.signOut") }
                    .accessibilityIdentifier("onboarding.leaveConfirmButton")
                Button(role: .cancel) {} label: { Text("common.cancel") }
            } message: {
                Text("onb.leave.message")
            }
            // Ready has a Back too (ENTRY-07), but no place in the bar: the four counted steps are done.
            if let position = viewModel.step.progressPosition {
                StepProgressBar(current: position, total: OnboardingStep.counted.count)
            } else {
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.top, Spacing.xs)
    }

    private func back() {
        if viewModel.step == .about { confirmsLeave = true } else { viewModel.goBack() }
    }

    // MARK: - Steps

    @ViewBuilder
    private var stepView: some View {
        switch viewModel.step {
        case .about: AboutStepView(viewModel: viewModel)
        case .workplace: WorkplaceStepView(viewModel: viewModel)
        case .profession: ProfessionStepView(viewModel: viewModel)
        case .services: ServicesStepView(viewModel: viewModel)
        case .ready: ReadyStepView(viewModel: viewModel)
        }
    }

    /// The next screen slides in from the trailing edge, and from the leading one when she goes back; with Reduce
    /// Motion or Prefer Cross-Fade it only fades.
    private var transition: AnyTransition {
        guard policy.allowsTravel else { return .opacity }
        let enter: Edge = viewModel.isMovingForward ? .trailing : .leading
        let leave: Edge = viewModel.isMovingForward ? .leading : .trailing
        return .asymmetric(
            insertion: .move(edge: enter).combined(with: .opacity),
            removal: .move(edge: leave).combined(with: .opacity)
        )
    }
}
