//
//  HeroSurface.swift
//  BelloHub
//

import SwiftUI

/// The graphite hero surface: a 160 degree gradient with two radial glows (rose from the top
/// trailing corner, sage from the bottom leading corner). With `isAnimated` the glows drift slowly and
/// a sheen crosses the card once (docs/09-MOTION.md section 3.7). The drift runs only while the view is on
/// screen and the scene is active, stops after 60 s, and never runs with Reduce Motion or Low Power Mode. Each time the
/// screen shows again it moves for another 60 s, from where it stopped (`AmbientClock`). The animated
/// card also carries a "mist": a second, fainter orange cloud on its own slow path, so the glow seems to breathe and
/// roam instead of only sliding. It uses the same limits, and it freezes where it is when the 60 s end.
/// `showsSheen: false` keeps the drift and the mist without the sheen, on a screen whose one shining element is
/// something else (Plan's purchase button, `ShineSweep`).
struct HeroSurface: View {
    var isAnimated = false
    var showsSheen = true
    @Environment(\.motionPolicy) private var policy
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.tabVisits) private var tabVisits
    @State private var clock = AmbientClock()

    var body: some View {
        TimelineView(.animation(minimumInterval: Motion.ambientFrame, paused: !clock.isRunning)) { context in
            let elapsed = clock.elapsed(at: context.date)
            let drift = Self.drift(elapsed: elapsed)
            ZStack {
                LinearGradient(
                    colors: [HeroPalette.gradientStart, HeroPalette.gradientEnd],
                    startPoint: UnitPoint(x: 0.3, y: 0), endPoint: UnitPoint(x: 0.7, y: 1)
                )
                glow(HeroPalette.glowRose, opacity: HeroPalette.glowRoseOpacity, corner: .topTrailing, drift: drift)
                glow(HeroPalette.glowSage, opacity: HeroPalette.glowSageOpacity, corner: .bottomLeading, drift: -drift)
                mist(elapsed: elapsed)
            }
        }
        .overlay {
            if isAnimated, showsSheen, policy.allowsTravel { HeroSheen(visit: tabVisits) }
        }
        .task(id: moves) { await move() }
        .accessibilityHidden(true)
    }

    private var moves: Bool {
        isAnimated && policy.allowsAmbient && scenePhase == .active
    }

    /// Leaving the screen, or `moves` turning false, ends the task and stops the clock where it is.
    private func move() async {
        guard moves else { return }
        let run = clock.start(at: .now)
        try? await Task.sleep(for: .seconds(Motion.ambientLimit))
        clock.stop(run, at: .now)
    }

    /// -1 to 1, a sine over the 28 s period (14 s each way); 0 at rest.
    static func drift(elapsed: TimeInterval) -> CGFloat {
        CGFloat(sin(elapsed * 2 * .pi / (Motion.Duration.glow * 2)))
    }

    private func glow(_ color: Color, opacity: Double, corner: Alignment, drift: CGFloat) -> some View {
        GeometryReader { proxy in
            let side = max(proxy.size.width, proxy.size.height) * 0.9
            RadialGradient(
                colors: [color.opacity(opacity), color.opacity(0)],
                center: .center, startRadius: 0, endRadius: side / 2
            )
            .frame(width: side, height: side)
            .scaleEffect(1 + 0.06 * (drift + 1))
            .directionalOffset(x: drift * proxy.size.width * 0.06, y: drift * proxy.size.height * 0.05)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: corner)
            .offset(x: corner == .topTrailing ? side * 0.25 : -side * 0.25,
                    y: corner == .topTrailing ? -side * 0.25 : side * 0.25)
        }
    }

    /// A fainter orange cloud that wanders on two slow periods (19 s across, 13 s up and down) and breathes (9 s).
    @ViewBuilder
    private func mist(elapsed: TimeInterval) -> some View {
        if isAnimated && policy.allowsAmbient {
            let across = CGFloat(sin(elapsed * 2 * .pi / 19))
            let upDown = CGFloat(sin(elapsed * 2 * .pi / 13 + 1.1))
            let breath = CGFloat(sin(elapsed * 2 * .pi / 9))
            GeometryReader { proxy in
                let side = max(proxy.size.width, proxy.size.height) * 0.8
                RadialGradient(
                    colors: [HeroPalette.glowRose.opacity(HeroPalette.mistOpacity), HeroPalette.glowRose.opacity(0)],
                    center: .center, startRadius: 0, endRadius: side / 2
                )
                .frame(width: side, height: side)
                .scaleEffect(1 + 0.12 * breath)
                .directionalOffset(x: across * proxy.size.width * 0.28, y: upDown * proxy.size.height * 0.22)
                .frame(width: proxy.size.width, height: proxy.size.height, alignment: .center)
            }
        }
    }
}
