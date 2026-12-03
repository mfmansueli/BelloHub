//
//  LaunchOpening.swift
//  BelloHub
//

import SwiftUI

/// The animated icon over the app while it opens from cold (D165). The app loads underneath, a touch skips it, and Face
/// ID is asked when it ends (`isLaunchOpening`). With Reduce Motion the still icon and its name show for a moment.
/// VoiceOver goes straight to the screen under it.
struct LaunchOpening: ViewModifier {
    /// The first screen is known (`RootStage` is past `loading`).
    let isReady: Bool

    @State private var model = LaunchOpeningModel(plays: LaunchOpeningRule.plays)
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.motionPolicy) private var policy

    func body(content: Content) -> some View {
        content
            .environment(\.isLaunchOpening, model.isShowing)
            .overlay {
                if model.isShowing { opening.transition(.opacity) }
            }
            .animation(policy.allowsFade ? Motion.ease(Motion.Duration.fade) : nil, value: model.isShowing)
            .onChange(of: isReady, initial: true) { _, ready in model.setReady(ready) }
            .onChange(of: scenePhase, initial: true) { _, phase in
                if phase == .active { model.begin(now: .now) }
            }
            .task(id: model.phase) {
                guard case .playing = model.phase else { return }
                let length = policy.allowsMovement
                    ? BrandOpeningTimeline.duration : BrandOpeningTimeline.stillDuration
                try? await Task.sleep(for: .seconds(length))
                if !Task.isCancelled { model.end() }
            }
    }

    private var opening: some View {
        ZStack {
            Palette.bg
            TimelineView(.animation(paused: !policy.allowsMovement)) { context in
                BrandOpening(
                    time: policy.allowsMovement ? model.time(at: context.date) : BrandOpeningTimeline.duration
                )
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .onTapGesture { model.end() }
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("launch.opening")
        .accessibilityHidden(!LaunchOpeningRule.isSeenByTests)
    }
}

extension View {
    /// The animated icon over this app while it opens from cold.
    func launchOpening(isReady: Bool) -> some View { modifier(LaunchOpening(isReady: isReady)) }
}
