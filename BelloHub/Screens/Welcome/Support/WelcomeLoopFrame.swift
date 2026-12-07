//
//  WelcomeLoopFrame.swift
//  BelloHub
//

import Foundation

/// Where one piece of the welcome loop is at one moment, in the canvas's design points (a 350 pt wide stage): a move,
/// a scale on each axis, a turn in degrees, an opacity, and one length for the piece that grows (the record's card).
/// The view turns it into offset, scale, rotation and opacity; in right to left it mirrors the moves and the turn.
struct WelcomeLoopFrame: Equatable, Sendable {
    var dx = 0.0
    var dy = 0.0
    var scaleX = 1.0
    var scaleY = 1.0
    var rotation = 0.0
    var opacity = 1.0
    var length = 0.0

    /// Whether the piece draws anything: a piece at no opacity is left out of the frame altogether.
    var isShown: Bool { opacity > 0.001 }
}
