//
//  EmptyArtDrift.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// How the parts of an empty state's picture float (D161 E1, canvas ficha-2026-12, "V2"): each goes a few points away
/// and comes back, soft at both ends, and no two take the same time. Pure, so the paths are tested without a view.
enum EmptyArtDrift: CaseIterable {
    case circle
    case smallCircle
    case tile
    case symbol

    struct Pose: Equatable {
        var across: CGFloat = 0
        var down: CGFloat = 0
        var scale: CGFloat = 1
        var degrees: Double = 0
    }

    /// Seconds one way.
    var duration: TimeInterval {
        switch self {
        case .circle: 7
        case .smallCircle: 9
        case .tile: 8
        case .symbol: 5
        }
    }

    /// The far end of its way.
    var end: Pose {
        switch self {
        case .circle: Pose(across: -9, down: -7, scale: 1.06)
        case .smallCircle: Pose(across: 10, down: 6, scale: 1.1)
        case .tile: Pose(across: 5, down: -8, degrees: 8)
        case .symbol: Pose(down: -5)
        }
    }

    func pose(at elapsed: TimeInterval) -> Pose {
        let way = (elapsed / duration).truncatingRemainder(dividingBy: 2)
        let share = MistDrift.eased(way <= 1 ? way : 2 - way)
        return Pose(
            across: end.across * share, down: end.down * share, scale: 1 + (end.scale - 1) * share,
            degrees: end.degrees * share
        )
    }
}
