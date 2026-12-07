//
//  WelcomeLoopProperty.swift
//  BelloHub
//

import Foundation

/// One animatable value of a piece of the welcome loop (`WelcomeLoopFrame`).
enum WelcomeLoopProperty: CaseIterable, Sendable {
    case dx
    case dy
    case scaleX
    case scaleY
    case rotation
    case opacity
    case length

    /// The value a track holds when it never names this property.
    var resting: Double {
        switch self {
        case .scaleX, .scaleY, .opacity: 1
        case .dx, .dy, .rotation, .length: 0
        }
    }
}
