//
//  MistDrift.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// Where each cloud of the mist is after some seconds (D164, canvas formularios-r2-2026-12 part 9). Each wanders over
/// the whole screen on a closed path of its own, soft at every turn, and no two take the same time, so the plain
/// background is always in view somewhere. Pure, so the paths are tested without a view.
enum MistDrift {
    /// A place of the path: when the cloud is there, as a share of its round, and the top leading corner of its
    /// square, as shares of the width and the height.
    struct Stop: Equatable {
        let time: Double
        let place: CGPoint

        init(_ time: Double, _ across: CGFloat, _ down: CGFloat) {
            self.time = time
            place = CGPoint(x: across, y: down)
        }
    }

    /// One cloud: its path, and how long its round is beside the fastest cloud's.
    struct Cloud: Equatable {
        let round: Double
        let stops: [Stop]
    }

    /// The brand's orange, the client's two colors, the teal, in the order they are drawn.
    static let clouds = [
        Cloud(round: 1, stops: [
            Stop(0, -0.18, -0.08), Stop(0.22, 0.52, 0.06), Stop(0.46, 0.60, 0.58), Stop(0.70, -0.12, 0.74),
            Stop(0.86, 0.08, 0.30), Stop(1, -0.18, -0.08)
        ]),
        Cloud(round: 1.2, stops: [
            Stop(0, 0.58, 0), Stop(0.25, 0.30, 0.40), Stop(0.48, -0.20, 0.66), Stop(0.72, -0.14, 0.12),
            Stop(0.88, 0.30, -0.06), Stop(1, 0.58, 0)
        ]),
        Cloud(round: 1.4, stops: [
            Stop(0, 0.10, 0.40), Stop(0.24, -0.16, 0.02), Stop(0.50, 0.56, 0.22), Stop(0.76, 0.44, 0.80),
            Stop(1, 0.10, 0.40)
        ]),
        Cloud(round: 1.3, stops: [
            Stop(0, 0.50, 0.70), Stop(0.28, -0.14, 0.48), Stop(0.54, 0.20, -0.04), Stop(0.80, 0.62, 0.30),
            Stop(1, 0.50, 0.70)
        ])
    ]

    /// A cloud is this share of the width, and never wider than `maxDiameter`.
    static let diameterShare: CGFloat = 0.64
    static let maxDiameter: CGFloat = 290

    static func diameter(in size: CGSize) -> CGFloat {
        min(size.width * diameterShare, maxDiameter)
    }

    /// Seconds of cloud `index`'s round.
    static func round(_ index: Int) -> TimeInterval {
        clouds[index].round * Motion.mistRound
    }

    /// The center of cloud `index` after `elapsed` seconds.
    static func center(_ index: Int, elapsed: TimeInterval, in size: CGSize) -> CGPoint {
        let corner = place(index, elapsed: elapsed)
        let radius = diameter(in: size) / 2
        return CGPoint(x: corner.x * size.width + radius, y: corner.y * size.height + radius)
    }

    private static func place(_ index: Int, elapsed: TimeInterval) -> CGPoint {
        let stops = clouds[index].stops
        let time = (elapsed / round(index)).truncatingRemainder(dividingBy: 1)
        guard let next = stops.firstIndex(where: { $0.time > time }), next > 0 else { return stops[0].place }
        let from = stops[next - 1]
        let goal = stops[next]
        let share = CGFloat(eased((time - from.time) / (goal.time - from.time)))
        return CGPoint(
            x: from.place.x + (goal.place.x - from.place.x) * share,
            y: from.place.y + (goal.place.y - from.place.y) * share
        )
    }

    /// Slow at both ends, 0 to 1.
    static func eased(_ share: Double) -> Double {
        (1 - cos(.pi * share)) / 2
    }
}
