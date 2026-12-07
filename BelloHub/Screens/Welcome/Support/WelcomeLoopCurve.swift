//
//  WelcomeLoopCurve.swift
//  BelloHub
//

import Foundation

/// The curves of the welcome loop (canvas boas-vindas-v2-2026-12), as CSS `cubic-bezier` control points: the app's own
/// two (`Motion.ease` for almost everything, `Motion.soft` with its slight overshoot only for the allergy flag, the
/// check and the mark) and the four the canvas gave its morphs. Solved here rather than with SwiftUI's `UnitCurve`, so
/// the loop's whole timeline is plain arithmetic that a unit test can sample at any moment.
enum WelcomeLoopCurve: Sendable, Equatable {
    case linear
    /// `cubic-bezier(0.22, 1, 0.36, 1)`, `Motion.ease`.
    case ease
    /// `cubic-bezier(0.30, 1.25, 0.50, 1)`, `Motion.soft`.
    case soft
    /// `cubic-bezier(0.45, 0, 0.55, 1)`: a piece that travels from one place to another (the ghosts, the divider).
    case inOut
    /// `cubic-bezier(0.5, 0, 0.75, 0)`: a caption leaving.
    case accelerate
    /// `cubic-bezier(0.4, 0, 0.2, 1)`: the conversation folding back into its button.
    case standard
    /// `cubic-bezier(0.4, 0, 0.6, 1)`: the sheen crossing the record.
    case sweep

    /// The two control points of a CSS `cubic-bezier(x1, y1, x2, y2)`.
    private struct ControlPoints {
        let x1: Double
        let y1: Double
        let x2: Double
        let y2: Double
    }

    private var points: ControlPoints? {
        switch self {
        case .linear: nil
        case .ease: ControlPoints(x1: 0.22, y1: 1, x2: 0.36, y2: 1)
        case .soft: ControlPoints(x1: 0.30, y1: 1.25, x2: 0.50, y2: 1)
        case .inOut: ControlPoints(x1: 0.45, y1: 0, x2: 0.55, y2: 1)
        case .accelerate: ControlPoints(x1: 0.5, y1: 0, x2: 0.75, y2: 0)
        case .standard: ControlPoints(x1: 0.4, y1: 0, x2: 0.2, y2: 1)
        case .sweep: ControlPoints(x1: 0.4, y1: 0, x2: 0.6, y2: 1)
        }
    }

    /// How far along the change is at `progress` (0 to 1) of its time: 0 at the start, 1 at the end, past 1 for a
    /// moment with `soft`.
    func value(at progress: Double) -> Double {
        guard progress > 0 else { return 0 }
        guard progress < 1 else { return 1 }
        guard let points else { return progress }
        let cx = 3 * points.x1, bx = 3 * (points.x2 - points.x1) - cx, ax = 1 - cx - bx
        let cy = 3 * points.y1, by = 3 * (points.y2 - points.y1) - cy, ay = 1 - cy - by
        func curveX(_ along: Double) -> Double { ((ax * along + bx) * along + cx) * along }
        func slopeX(_ along: Double) -> Double { (3 * ax * along + 2 * bx) * along + cx }
        // Newton's method first (fast where the curve is steep), halving where it is flat or wanders off.
        var along = progress
        for _ in 0..<8 {
            let error = curveX(along) - progress
            let slope = slopeX(along)
            if abs(error) < 1e-6 || abs(slope) < 1e-6 { break }
            along -= error / slope
        }
        if along < 0 || along > 1 || abs(curveX(along) - progress) > 1e-4 {
            var (low, high) = (0.0, 1.0)
            along = progress
            for _ in 0..<40 {
                let found = curveX(along)
                if abs(found - progress) < 1e-7 { break }
                if found < progress { low = along } else { high = along }
                along = (low + high) / 2
            }
        }
        return ((ay * along + by) * along + cy) * along
    }
}
