//
//  ShineBand.swift
//  BelloHub
//

import SwiftUI

/// The band of light `ShineSweep` moves across a button, and the timing it follows. `progress` counts the crossings:
/// its whole part is how many are done and its fraction how far the current one is, so each crossing is one plain
/// animation from n to n + 1 and the band rests out of sight between them. Drawn in one fixed `Canvas`, because a
/// moving child view could enlarge the button's accessibility frame past its clipped capsule (Cue Studio's finding).
struct ShineBand: View, Animatable {
    var progress: Double

    /// The band's width, in points.
    static let width: CGFloat = 70
    /// Its tilt from vertical.
    static let tilt = Angle.degrees(15)

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        Canvas { context, size in
            guard let center = Self.center(progress: progress, width: size.width) else { return }
            let half = Self.width / 2
            context.translateBy(x: center, y: size.height / 2)
            context.rotate(by: Self.tilt)
            context.fill(
                Path(CGRect(x: -half, y: -size.height, width: Self.width, height: size.height * 2)),
                with: .linearGradient(
                    Gradient(colors: [
                        .white.opacity(0), .white.opacity(Motion.shinePeakOpacity), .white.opacity(0)
                    ]),
                    startPoint: CGPoint(x: -half, y: 0), endPoint: CGPoint(x: half, y: 0)
                )
            )
        }
    }

    // MARK: - Timing and geometry

    /// Where the band's middle is across a shape `width` wide, or nil between crossings. A crossing starts a band's
    /// width before the leading edge and ends a band's width past the trailing one, so it enters and leaves unseen.
    static func center(progress: Double, width: CGFloat) -> CGFloat? {
        let phase = progress - progress.rounded(.down)
        guard phase > 0 else { return nil }
        return -Self.width + (width + Self.width * 2) * CGFloat(phase)
    }

    /// Seconds after appearing at which each crossing starts: the first after `Motion.shineFirstDelay`, then one every
    /// `Motion.shineInterval`, none from `Motion.ambientLimit` on.
    static func crossingStarts(
        firstDelay: TimeInterval = Motion.shineFirstDelay, interval: TimeInterval = Motion.shineInterval,
        limit: TimeInterval = Motion.ambientLimit
    ) -> [TimeInterval] {
        guard interval > 0 else { return [] }
        return Array(stride(from: firstDelay, to: limit, by: interval))
    }
}
