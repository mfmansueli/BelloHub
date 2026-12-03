//
//  AmbientTimeline.swift
//  BelloHub
//

import SwiftUI

/// A decoration that moves by itself: its content is drawn again with the seconds it has moved so far. One place holds
/// the limits every such decoration has (docs/09-MOTION.md section 3.7): it moves only while its screen is shown and
/// the app is active, for `Motion.ambientLimit` at a time, and goes on from where it stopped (`AmbientClock`). It is
/// still with Reduce Motion, in Low Power Mode, in the UI tests and while it is drawn into a picture.
struct AmbientTimeline<Content: View>: View {
    var isOn = true
    @ViewBuilder let content: (TimeInterval) -> Content
    @Environment(\.motionPolicy) private var policy
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.isStaticRendering) private var isStaticRendering
    @State private var clock = AmbientClock()

    var body: some View {
        TimelineView(.animation(minimumInterval: Motion.ambientFrame, paused: !clock.isRunning)) { context in
            content(clock.elapsed(at: context.date))
        }
        .task(id: moves) { await move() }
    }

    private var moves: Bool {
        isOn && !isStaticRendering && policy.allowsAmbient && scenePhase == .active
    }

    /// Leaving the screen, or `moves` turning false, ends the task and stops the clock where it is.
    private func move() async {
        guard moves else { return }
        let run = clock.start(at: .now)
        try? await Task.sleep(for: .seconds(Motion.ambientLimit))
        clock.stop(run, at: .now)
    }
}
