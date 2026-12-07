//
//  WelcomeLoopTrack.swift
//  BelloHub
//

import Foundation

/// The timeline of one piece of the welcome loop: each property keeps its own keyframes (time, value, the curve that
/// arrives there), so a move and a fade can overlap, exactly as the canvas's tracks did (its `T()`). A property whose
/// first keyframe is after 0 starts where it ends, and one that ends before the loop's end goes back to where it
/// started, which is what makes the last frame the first (`isSeamless` checks it). Two keyframes at one moment are a
/// jump. Pure, so `WelcomeLoopTracksTests` samples every track at any moment.
struct WelcomeLoopTrack: Sendable {
    private struct Point: Sendable {
        let time: Double
        let value: Double
        let curve: WelcomeLoopCurve
    }

    private let points: [WelcomeLoopProperty: [Point]]
    private let length: Double

    init(_ keys: [WelcomeLoopKey], length: Double = WelcomeLoopSchedule.length) {
        self.length = length
        var points: [WelcomeLoopProperty: [Point]] = [:]
        for property in WelcomeLoopProperty.allCases {
            // In time order; keyframes at one moment keep the order they were written in (a jump).
            let named = keys.enumerated().compactMap { index, key in
                key.values[property].map { (index, Point(time: key.time, value: $0, curve: key.curve)) }
            }
            var list = named
                .sorted { $0.1.time == $1.1.time ? $0.0 < $1.0 : $0.1.time < $1.1.time }
                .map(\.1)
            if list.isEmpty { list = [Point(time: 0, value: property.resting, curve: .ease)] }
            if let first = list.first, first.time > 0, let last = list.last {
                list.insert(Point(time: 0, value: last.value, curve: .ease), at: 0)
            }
            if let last = list.last, last.time < length, let first = list.first {
                list.append(Point(time: length, value: first.value, curve: .ease))
            }
            points[property] = list
        }
        self.points = points
    }

    /// `property` at `time` seconds of the loop (any time: it wraps).
    func value(_ property: WelcomeLoopProperty, at time: Double) -> Double {
        guard let list = points[property], let first = list.first else { return property.resting }
        let moment = Self.wrapped(time, length: length)
        for index in list.indices.reversed() where list[index].time <= moment {
            let from = list[index]
            guard index + 1 < list.count else { return from.value }
            let to = list[index + 1]
            guard to.time > from.time else { return from.value }
            let progress = to.curve.value(at: (moment - from.time) / (to.time - from.time))
            return from.value + (to.value - from.value) * progress
        }
        return first.value
    }

    /// Every property at `time`.
    func frame(at time: Double) -> WelcomeLoopFrame {
        WelcomeLoopFrame(
            dx: value(.dx, at: time), dy: value(.dy, at: time), scaleX: value(.scaleX, at: time),
            scaleY: value(.scaleY, at: time), rotation: value(.rotation, at: time),
            opacity: value(.opacity, at: time), length: value(.length, at: time)
        )
    }

    /// The loop's last moment shows what its first does, for every property.
    var isSeamless: Bool {
        points.values.allSatisfy { list in
            guard let first = list.first, let last = list.last else { return true }
            return abs(first.value - last.value) < 0.001
        }
    }

    static func wrapped(_ time: Double, length: Double) -> Double {
        let remainder = time.truncatingRemainder(dividingBy: length)
        return remainder < 0 ? remainder + length : remainder
    }
}
