//
//  WelcomeFit.swift
//  BelloHub
//

import CoreGraphics

/// How the welcome's column shares the screen (D194): the loop's stage on top, as large as the room allows up to its
/// natural size, then the caption, the mark and the headline. On a short screen or at large text sizes the stage gets
/// smaller, never below `minimumStage`; past that the column scrolls. Pure, so every screen size is tested.
enum WelcomeFit {
    /// Above the stage, under the status bar.
    static let top = Spacing.sm
    /// The least space between the stage and the caption; the screen's spare height widens it.
    static let afterStage = Spacing.md
    /// The least space under the headline: the buttons' bar has its own padding.
    static let bottom = Spacing.sm
    /// The smallest stage that still reads.
    static let minimumStage: CGFloat = 200

    /// Where the blocks go in a column.
    struct Placement: Equatable {
        let stageHeight: CGFloat
        let restY: CGFloat
    }

    /// The stage's height: `natural` (its size at the column's width) when it fits with `rest` (caption, mark and
    /// headline) in `room` (the height between the status bar and the buttons), smaller when not, at least
    /// `minimumStage`.
    static func stageHeight(natural: CGFloat, rest: CGFloat, room: CGFloat) -> CGFloat {
        let available = room - top - afterStage - rest - bottom
        return max(min(natural, available), min(minimumStage, natural))
    }

    /// The height the column needs: the screen's room, or more when the text is too tall for it (then it scrolls).
    static func height(natural: CGFloat, rest: CGFloat, room: CGFloat) -> CGFloat {
        let stage = stageHeight(natural: natural, rest: rest, room: room)
        return max(room, top + stage + afterStage + rest + bottom)
    }

    /// The spare height is shared between the gap under the stage and the space under the headline, so on a tall
    /// iPhone the blocks spread out evenly.
    static func placement(natural: CGFloat, rest: CGFloat, room: CGFloat) -> Placement {
        let stage = stageHeight(natural: natural, rest: rest, room: room)
        let spare = height(natural: natural, rest: rest, room: room) - (top + stage + afterStage + rest + bottom)
        return Placement(stageHeight: stage, restY: top + stage + afterStage + spare / 2)
    }
}
