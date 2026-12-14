//
//  EmptyArtDrift.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// How the orbs of an empty state's art float (D161 E1, canvas ficha-2026-12, "V2"; MR-R9 "vagando devagar"): each goes
/// a few points away and comes back, soft at both ends, and no two take the same time. Pure, so the paths are tested
/// without a view.
enum EmptyArtDrift: CaseIterable {
    case orange
    case violet
    case pink

    struct Pose: Equatable {
        var across: CGFloat = 0
        var down: CGFloat = 0
        var scale: CGFloat = 1
    }

    /// Seconds one way.
    var duration: TimeInterval {
        switch self {
        case .orange: 7
        case .violet: 9
        case .pink: 8
        }
    }

    /// The far end of its way.
    var end: Pose {
        switch self {
        case .orange: Pose(across: -9, down: -7, scale: 1.06)
        case .violet: Pose(across: 10, down: 6, scale: 1.1)
        case .pink: Pose(across: 5, down: -8, scale: 1.04)
        }
    }

    func pose(at elapsed: TimeInterval) -> Pose {
        let way = (elapsed / duration).truncatingRemainder(dividingBy: 2)
        let share = MistDrift.eased(way <= 1 ? way : 2 - way)
        return Pose(across: end.across * share, down: end.down * share, scale: 1 + (end.scale - 1) * share)
    }
}
