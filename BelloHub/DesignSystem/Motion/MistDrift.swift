//
//  MistDrift.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// Where each cloud of the mist is after some seconds (D161, canvas ficha-2026-12). Pure, so the paths are tested
/// without a view. Distances are parts of the mist's own size, so the same drift fits a cover and a whole screen.
struct MistDrift: Equatable {
    /// One cloud: where it rests, how far it goes and how much it grows on the way.
    struct Cloud: Equatable {
        /// Center at rest, as a part of the width and the height.
        let rest: CGPoint
        /// How far the center goes, as a part of the width.
        let travel: CGSize
        let growth: CGFloat
        /// Diameter, as a part of the width.
        let diameter: CGFloat
    }

    let center: CGPoint
    let scale: CGFloat

    /// The four clouds, in the order they are drawn: the brand's orange, the client's two colors, the teal.
    static let clouds = [
        Cloud(
            rest: CGPoint(x: 0.10, y: 0.12), travel: CGSize(width: 0.38, height: 0.23), growth: 1.15, diameter: 1.05
        ),
        Cloud(
            rest: CGPoint(x: 0.95, y: 0.10), travel: CGSize(width: -0.43, height: 0.15), growth: 1.2, diameter: 1.0
        ),
        Cloud(
            rest: CGPoint(x: 0.35, y: 0.75), travel: CGSize(width: -0.28, height: -0.20), growth: 1.25, diameter: 0.9
        ),
        Cloud(
            rest: CGPoint(x: 0.92, y: 0.80), travel: CGSize(width: -0.36, height: -0.28), growth: 1.15, diameter: 0.85
        )
    ]

    /// Seconds cloud `index` takes one way: spread over `Motion.mistOneWay`, so no two ever move together.
    static func oneWay(_ index: Int) -> TimeInterval {
        let range = Motion.mistOneWay
        let step = (range.upperBound - range.lowerBound) / Double(max(clouds.count - 1, 1))
        return range.lowerBound + step * Double(index)
    }

    /// 0 at rest, 1 at the far end, soft at both, back and forth.
    static func progress(_ index: Int, elapsed: TimeInterval) -> CGFloat {
        CGFloat((1 - cos(.pi * elapsed / oneWay(index))) / 2)
    }

    init(_ index: Int, elapsed: TimeInterval, in size: CGSize) {
        let cloud = Self.clouds[index]
        let progress = Self.progress(index, elapsed: elapsed)
        center = CGPoint(
            x: cloud.rest.x * size.width + cloud.travel.width * size.width * progress,
            y: cloud.rest.y * size.height + cloud.travel.height * size.width * progress
        )
        scale = 1 + (cloud.growth - 1) * progress
    }
}
