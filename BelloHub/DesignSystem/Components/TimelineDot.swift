//
//  TimelineDot.swift
//  BelloHub
//

import SwiftUI

/// The dot of a `TimelineRow`: its color says the area the moment belongs to (D158), or that it asks for care, or that
/// it is quiet. A line of fields (D163) adds how far each field is. The row's words always say the same, so the color
/// never stands alone.
enum TimelineDot: Equatable {
    case area(IconTile.Area)
    /// Something to watch: a reaction.
    case alert
    /// Nothing to do: a change, a visit that did not happen.
    case quiet
    /// Written with no day of its own, or a field still empty.
    case hollow
    /// The field being filled in, and the next step of a line of steps.
    case open
    /// Needed to finalize, and still empty.
    case needed
    /// Repeated from another visit, not yet hers to keep.
    case repeated
    /// Corrected after it was written.
    case changed
    /// A new field she can make here.
    case add

    var color: Color {
        switch self {
        case .area(let area): area.icon
        case .alert: Palette.coralText
        // `ink3` would be under 3:1 on the mist.
        case .quiet, .hollow: Palette.ink2
        case .open, .add: Palette.accent
        case .needed: Palette.amberDeepText
        case .repeated: IconTile.Area.clients.icon
        case .changed: IconTile.Area.forms.icon
        }
    }

    /// The ring of a dot that is not filled; nil for a filled one.
    var ring: CGFloat? {
        switch self {
        case .hollow: 2
        case .repeated: 3
        default: nil
        }
    }

    /// The dots that ask for something now have a soft halo.
    var hasHalo: Bool { self == .open || self == .needed }
}
