//
//  TimelineDot.swift
//  BelloHub
//

import SwiftUI

/// The dot of a `TimelineRow`: its color says the area the moment belongs to (D158), or that it asks for care, or that
/// it is quiet. The row's words always say the same, so the color never stands alone.
enum TimelineDot: Equatable {
    case area(IconTile.Area)
    /// Something to watch: a reaction.
    case alert
    /// Nothing to do: a change, a visit that did not happen.
    case quiet
    /// Written with no day of its own.
    case hollow

    var color: Color {
        switch self {
        case .area(let area): area.icon
        case .alert: Palette.coralText
        // `ink3` would be under 3:1 on the mist.
        case .quiet, .hollow: Palette.ink2
        }
    }
}
