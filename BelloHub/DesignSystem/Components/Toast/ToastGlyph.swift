//
//  ToastGlyph.swift
//  BelloHub
//

import SwiftUI

/// The toast's icon and its one gesture on arrival (docs/plans/toasts.md section 1.4). What went well is a plain mark
/// in the words' color, as drawn; what waits or went wrong keeps its colored disc, so it is told apart at a glance. It
/// grows with the seal's one overshoot, then the check draws, the plane flies in the reading direction, the clock's
/// hands turn or the "!" shakes pinned at its foot. With Reduce Motion it arrives still and finished; `working`
/// is the system spinner. Decorative: the words beside it say what happened.
struct ToastGlyph: View {
    let glyph: ToastPill.Glyph

    @ScaledMetric(relativeTo: .subheadline) private var size: CGFloat = 26
    /// A mark with no disc around it.
    @ScaledMetric(relativeTo: .subheadline) private var markSize: CGFloat = 18
    @Environment(\.motionPolicy) private var policy
    @State private var discShown = false
    @State private var checkDrawn: CGFloat = 0
    @State private var planeArrived = false
    @State private var clockTurns = 0
    @State private var shakes = 0

    var body: some View {
        Group {
            if glyph == .working {
                ProgressView()
                    .tint(ToastPalette.action)
            } else {
                ZStack {
                    if let disc { Circle().fill(disc) }
                    symbol
                }
                .scaleEffect(discShown ? 1 : ToastMotion.discStartScale)
            }
        }
        .frame(width: disc == nil ? markSize : size, height: disc == nil ? markSize : size)
        .accessibilityHidden(true)
        .onAppear(perform: arrive)
    }

    private var checkStroke: StrokeStyle {
        StrokeStyle(lineWidth: markSize * 0.12, lineCap: .round, lineJoin: .round)
    }

    private var shakeStep: Double {
        ToastMotion.shakeDuration / Double(ToastMotion.shakeAngles.count)
    }

    private var disc: Color? {
        switch glyph {
        case .done, .sent, .working: nil
        case .waiting: ToastPalette.waitingDisc
        case .problem: ToastPalette.problemDisc
        }
    }

    @ViewBuilder
    private var symbol: some View {
        switch glyph {
        case .done:
            CheckShape()
                .trim(from: 0, to: checkDrawn)
                .stroke(ToastPalette.ink, style: checkStroke)
                .frame(width: markSize, height: markSize)
                .environment(\.layoutDirection, .leftToRight)
        case .sent:
            Image(icon: .send)
                .scaledIconFont(markSize * 0.83, weight: .semibold)
                .foregroundStyle(ToastPalette.ink)
                .opacity(planeArrived ? 1 : 0)
                .directionalOffset(x: planeArrived ? 0 : -ToastMotion.planeTravel)
        case .waiting:
            Image(icon: .clock)
                .scaledIconFont(size * 0.52, weight: .semibold)
                .foregroundStyle(ToastPalette.glyph)
                .symbolEffect(.rotate.byLayer, options: .nonRepeating, value: clockTurns)
        case .problem:
            Image(icon: .exclamation)
                .scaledIconFont(size * 0.5, weight: .bold)
                .foregroundStyle(ToastPalette.glyph)
                .keyframeAnimator(initialValue: 0.0, trigger: shakes) { content, angle in
                    content.rotationEffect(.degrees(angle), anchor: .bottom)
                } keyframes: { _ in
                    KeyframeTrack {
                        LinearKeyframe(ToastMotion.shakeAngles[0], duration: shakeStep)
                        LinearKeyframe(ToastMotion.shakeAngles[1], duration: shakeStep)
                        LinearKeyframe(ToastMotion.shakeAngles[2], duration: shakeStep)
                        LinearKeyframe(ToastMotion.shakeAngles[3], duration: shakeStep)
                    }
                }
        case .working:
            EmptyView()
        }
    }

    private func arrive() {
        guard ToastMotion.glyphArrival(policy: policy) == .animated else {
            discShown = true
            checkDrawn = 1
            planeArrived = true
            return
        }
        let overshoot = glyph == .done || glyph == .sent
        let pop = overshoot ? Motion.soft(ToastMotion.discDuration) : Motion.ease(ToastMotion.discDuration)
        withAnimation(pop.delay(ToastMotion.discDelay)) { discShown = true }
        withAnimation(Motion.ease(ToastMotion.checkDuration).delay(ToastMotion.checkDelay)) { checkDrawn = 1 }
        withAnimation(Motion.ease(ToastMotion.planeDuration).delay(ToastMotion.planeDelay)) { planeArrived = true }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(ToastMotion.clockDelay))
            clockTurns += 1
            shakes += 1
        }
    }
}

#Preview {
    HStack(spacing: Spacing.md) {
        ForEach(ToastPill.Glyph.allCases, id: \.self) { ToastGlyph(glyph: $0) }
    }
    .padding()
    .background(ToastPalette.fill)
}
