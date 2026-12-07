//
//  WelcomeLoopKey.swift
//  BelloHub
//

import Foundation

/// One keyframe of a welcome-loop track: at `time` (seconds of the 15 s loop) the named values are reached, arriving
/// along `curve`. Written as the canvas wrote them (`[t, {x, y, s, o}, easing]`), so its timeline reads the same here.
struct WelcomeLoopKey: Sendable {
    let time: Double
    let values: [WelcomeLoopProperty: Double]
    let curve: WelcomeLoopCurve

    /// `dx`, `dy` move, `sc` sets both scales (`sx`, `sy` one each), `rot` turns in degrees, `op` is the opacity and
    /// `len` the length of the piece that grows: short names, so a track reads as the canvas's `{x, y, s, o}`.
    static func at(
        _ time: Double, _ curve: WelcomeLoopCurve = .ease, dx: Double? = nil, dy: Double? = nil, sc: Double? = nil,
        sx: Double? = nil, sy: Double? = nil, rot: Double? = nil, op: Double? = nil, len: Double? = nil
    ) -> WelcomeLoopKey {
        var values: [WelcomeLoopProperty: Double] = [:]
        values[.dx] = dx
        values[.dy] = dy
        values[.scaleX] = sx ?? sc
        values[.scaleY] = sy ?? sc
        values[.rotation] = rot
        values[.opacity] = op
        values[.length] = len
        return WelcomeLoopKey(time: time, values: values, curve: curve)
    }
}
