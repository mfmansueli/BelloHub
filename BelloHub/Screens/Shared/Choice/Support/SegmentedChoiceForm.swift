//
//  SegmentedChoiceForm.swift
//  BelloHub
//

import SwiftUI

/// The forms a `SegmentedChoiceRow` may take, in the order it tries them, and the text sizes its one row tries (SEG-1
/// D113, D136). The rule is pure so it is tested without a view.
///
/// 1. Two to four options: one row of equal cells (`SegmentGrid`), always (D136, owner 2026-11-30, IMG_7884: the
///    prototype's single row, not D124's two rows). Since D187 (owner 2026-12-05) it is the only form of a switch: the
///    system segments, always a capsule, are gone. Its words follow Dynamic Type up to the largest size at which
///    every option fits whole on one line (`textSizes(upTo:)`, largest first); past it they hold that size and the
///    Large Content Viewer shows the option under her finger, as the system tab bar does.
/// 2. More than four options: the menu row. A row of five or more is a form, not a switch (D108 rule 3).
enum SegmentedChoiceForm: Hashable {
    case grid(columns: Int, rows: Int)
    case menu

    /// More options than this are a menu.
    static let gridLimit = 4

    /// The one row for two to four options, the menu for more.
    static func candidates(optionCount: Int) -> [SegmentedChoiceForm] {
        (2...gridLimit).contains(optionCount) ? [.grid(columns: optionCount, rows: 1)] : [.menu]
    }

    /// The text sizes the one row tries, largest first: her own size, then each smaller one. The first at which every
    /// word fits whole wins; the smallest is the last resort, where a word too long still shrinks rather than wraps.
    static func textSizes(upTo size: DynamicTypeSize) -> [DynamicTypeSize] {
        DynamicTypeSize.allCases.filter { $0 <= size }.reversed()
    }

    /// One try of the one row: its words at `textSize` at most, on one line, or for the last resort on up to two lines.
    struct RowTry: Hashable {
        let textSize: DynamicTypeSize
        let wrapsBetweenWords: Bool
    }

    /// The tries of the one row, in order: one line at each size from hers down, then the last resort (what
    /// `ViewThatFits` shows when nothing fits): an option of several words on two lines ("Fachperson im
    /// Gesundheitswesen"), a word too long shrinking a little. With phrases to break (`hasPhrases`) it takes her own
    /// size up to the largest standard one: two lines hold there, and below the accessibility sizes the words keep
    /// following Dynamic Type (the smallest size held them at 14 pt whatever she chose: the audit's dynamicType finding
    /// on the German export audience). Single words have nowhere to break, so a larger size would cut the longest
    /// ("Informações" on a 375 pt iPhone): they all hold the smallest size. Each try is unique: `ViewThatFits` stops
    /// the app on two children with one id.
    ///
    /// At the accessibility sizes phrases do not shrink below the largest standard size to stay on one line: past it
    /// they break onto two lines there, so the words keep growing with hers (MR-C15, FD-45: "Depois do / atendimento"
    /// at the largest text, not a small line). Below the accessibility sizes the one line wins, as D136 asks.
    static func rowTries(upTo size: DynamicTypeSize, hasPhrases: Bool) -> [RowTry] {
        let twoLines = hasPhrases ? min(size, .xxxLarge) : .xSmall
        let oneLine = textSizes(upTo: size).filter { !hasPhrases || !size.isAccessibilitySize || $0 >= twoLines }
        return oneLine.map { RowTry(textSize: $0, wrapsBetweenWords: false) }
            + [RowTry(textSize: twoLines, wrapsBetweenWords: true)]
    }

    /// The grid's column count; nil for the other forms.
    var gridColumns: Int? {
        guard case let .grid(columns, _) = self else { return nil }
        return columns
    }

    /// The identifier suffix of the grid's container, which tells a UI test where each cell sits
    /// (`<identifier>.grid.<columns>x<rows>`).
    var gridTag: String? {
        guard case let .grid(columns, rows) = self else { return nil }
        return "grid.\(columns)x\(rows)"
    }
}
