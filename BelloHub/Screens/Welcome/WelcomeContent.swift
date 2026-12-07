//
//  WelcomeContent.swift
//  BelloHub
//

import SwiftUI

/// The welcome's column (D194): the loop that shows what the app does, its caption, the mark and the headline. It owns
/// the loop's clock, so the stage and the caption move together, and decides how the loop plays: moving or as stills
/// (Reduce Motion, Low Power Mode), and only while this screen is in front and the app active.
struct WelcomeContent: View {
    /// The visible height between the status bar and the buttons.
    let room: CGFloat

    @State private var viewModel = WelcomeLoopViewModel()
    @State private var isVisible = false
    @Environment(\.motionPolicy) private var policy
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.isStaticRendering) private var isStaticRendering

    private var mode: WelcomeLoopMode {
        WelcomeLoopMode.mode(
            reduceMotion: !policy.allowsTravel || policy.uiTesting, lowPowerMode: policy.lowPowerMode
        )
    }

    /// A picture never plays; a UI test only with `-uiAnimate` (the policy's testing switch is off then).
    private var isHeld: Bool {
        isStaticRendering || policy.uiTesting
    }

    var body: some View {
        WelcomeColumnLayout(room: room) {
            WelcomeLoopStage(viewModel: viewModel, mode: mode)
            WelcomeIntro(viewModel: viewModel, mode: mode)
        }
        .padding(.horizontal, Spacing.gutter)
        .onAppear {
            isVisible = true
            update()
        }
        .onDisappear {
            isVisible = false
            update()
        }
        .onChange(of: scenePhase) { update() }
        .onChange(of: isHeld) { update() }
    }

    private func update() {
        viewModel.update(isVisible: isVisible, isActive: scenePhase == .active, isHeld: isHeld)
    }
}

#Preview {
    WelcomeContent(room: 700).background(Palette.bg)
}
