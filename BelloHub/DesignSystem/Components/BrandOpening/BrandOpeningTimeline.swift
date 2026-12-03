//
//  BrandOpeningTimeline.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// The animated icon as a pure function of time (D165): one drop is born as the tip of the b and fills the letter, the
/// green comes out from behind it, the orange opens from inside the bowl, the icon rises and "Bello" and "Hub" stack
/// under it. Every frame is worked out from `time` alone, so it can be tested and drawn at any moment.
struct BrandOpeningTimeline: Equatable {
    /// From the first frame to the still icon with its name.
    static let duration: TimeInterval = 1.95
    /// How long the still icon with its name stays with Reduce Motion.
    static let stillDuration: TimeInterval = 0.5

    let time: TimeInterval

    // MARK: Parts, from 0 to 1

    /// The drop's whole way, before the letter is the icon's own.
    var start: CGFloat { span(0, 0.5) }
    var born: CGFloat { Self.spring(part(start, 0, 0.24)) }
    /// How much of the line the head has run.
    var run: CGFloat { Self.smooth(part(start, 0.11, 0.72)) }
    /// How much of the icon's own letter is in the mix, so the drop ends as the exact letter.
    var letter: CGFloat { part(start, 0.82, 1) }
    /// How soft the drop is: it melts while it runs and is sharp at the end.
    var softness: CGFloat { 40 * (1 - part(start, 0.74, 0.98)) }
    var reliefTime: CGFloat { span(0.44, 0.78) }
    var relief: CGFloat { Self.back(reliefTime) }
    var orange: CGFloat { Self.inOut(span(0.46, 0.86)) }
    /// The icon moves up and gets a little smaller to make room for the name.
    var lift: CGFloat { Self.spring(span(0.76, 1.5)) }
    /// A breath when the orange closes.
    var breath: CGFloat {
        let settle = span(0.66, 1)
        return 1 + 0.035 * sin(.pi * settle) * (1 - settle * 0.3)
    }
    var isLetterWhole: Bool { start >= 1 }

    /// How full the letter is behind the head at a point of the line: it plumps up a little over and comes to rest.
    func fill(at share: CGFloat) -> CGFloat {
        let passed = 0.11 + Self.smoothInverse(share) * 0.61
        let age = part(start, passed, passed + 0.22)
        return 0.7 + 0.27 * Self.spring(age) + 0.07 * sin(.pi * part(start, passed + 0.02, passed + 0.24))
    }

    // MARK: Name

    struct Word: Equatable {
        /// 0 before it comes out from under the icon, 1 at rest.
        let progress: CGFloat
        /// From a round block (0) to letters (1).
        var letters: CGFloat { BrandOpeningTimeline.soft(min(max((progress - 0.12) / 0.6, 0), 1)) }
        var scale: CGFloat { 0.3 + 0.7 * BrandOpeningTimeline.spring(min(max(progress / 0.8, 0), 1)) }
        var height: CGFloat { 0.5 + 0.5 * BrandOpeningTimeline.soft(min(max(progress / 0.5, 0), 1)) }
        /// How far above its place it still is.
        var drop: CGFloat { 1 - BrandOpeningTimeline.spring(min(max(progress / 0.7, 0), 1)) }
        /// The block fades into the letters.
        var block: CGFloat { 1 - BrandOpeningTimeline.soft(min(max((letters - 0.1) / 0.6, 0), 1)) }
    }

    /// "Bello" first, then "Hub" from under it.
    func word(_ index: Int) -> Word {
        let from = 0.86 + 0.16 * Double(index)
        return Word(progress: span(from, from + 0.92))
    }

    // MARK: Curves

    private func span(_ from: Double, _ to: Double) -> CGFloat { CGFloat(min(max((time - from) / (to - from), 0), 1)) }

    private func part(_ value: CGFloat, _ from: CGFloat, _ to: CGFloat) -> CGFloat {
        min(max((value - from) / (to - from), 0), 1)
    }

    static func soft(_ value: CGFloat) -> CGFloat { 0.5 - 0.5 * cos(.pi * value) }
    static func smooth(_ value: CGFloat) -> CGFloat { value * value * (3 - 2 * value) }
    /// The moment at which `smooth` reaches a value.
    static func smoothInverse(_ value: CGFloat) -> CGFloat { 0.5 - sin(asin(1 - 2 * min(max(value, 0), 1)) / 3) }
    static func inOut(_ value: CGFloat) -> CGFloat {
        value < 0.5 ? 4 * value * value * value : 1 - pow(-2 * value + 2, 3) / 2
    }
    /// One soft overshoot.
    static func back(_ value: CGFloat) -> CGFloat {
        let over: CGFloat = 1.4
        return 1 + (over + 1) * pow(value - 1, 3) + over * pow(value - 1, 2)
    }
    /// Plumps over its size and settles.
    static func spring(_ value: CGFloat) -> CGFloat {
        if value <= 0 { return 0 }
        if value >= 1 { return 1 }
        return 1 - exp(-6 * value) * cos(9 * value) * (1 - value)
    }
}
