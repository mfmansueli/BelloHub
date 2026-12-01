//
//  WelcomeFit.swift
//  BelloHub
//

import CoreGraphics

/// When Welcome shows its sample record and where its two blocks go (layout B, D114). One owner for the owner's fit
/// rule: at the screen's height the record shows only when it fits above the lockup, the headline and the rows; when
/// it does not, the record steps aside and the rest is centered, never the rows. `WelcomeColumnLayout` places with it,
/// `WelcomeFitTests` checks it on an iPhone SE and a 390 x 844 iPhone in every localization.
enum WelcomeFit {
    /// Above the record (or the lockup), under the status bar.
    static let top = Spacing.sm
    /// The least space between the record and the lockup; the screen's spare height widens it.
    static let afterCard = Spacing.md
    /// The least space under the rows: the buttons' bar has its own padding.
    static let bottom = Spacing.sm

    /// Where the blocks go in a column of `height`: `cardY` nil when the record steps aside.
    struct Placement: Equatable {
        let cardY: CGFloat?
        let restY: CGFloat
    }

    /// Whether the record fits: `card` and `rest` (lockup, headline and rows) at their natural heights, `room` the
    /// height between the status bar and the buttons. Before they are measured (zero) it does not show.
    static func showsCard(card: CGFloat, rest: CGFloat, room: CGFloat) -> Bool {
        guard card > 0, rest > 0 else { return false }
        return top + card + afterCard + rest + bottom <= room
    }

    /// The height the column needs: the screen's room, or more when the text is too tall for it (then it scrolls).
    static func height(card: CGFloat, rest: CGFloat, room: CGFloat) -> CGFloat {
        let needed = showsCard(card: card, rest: rest, room: room)
            ? top + card + afterCard + rest + bottom
            : top + rest + bottom
        return max(room, needed)
    }

    /// With the record, the spare height is shared between the gap under it and the space under the rows, so on a
    /// tall iPhone the blocks spread out evenly; without it, the rest is centered in the room.
    static func placement(card: CGFloat, rest: CGFloat, room: CGFloat) -> Placement {
        let height = height(card: card, rest: rest, room: room)
        if showsCard(card: card, rest: rest, room: room) {
            let spare = height - (top + card + afterCard + rest + bottom)
            return Placement(cardY: top, restY: top + card + afterCard + spare / 2)
        }
        let spare = height - (top + rest + bottom)
        return Placement(cardY: nil, restY: top + spare / 2)
    }
}
