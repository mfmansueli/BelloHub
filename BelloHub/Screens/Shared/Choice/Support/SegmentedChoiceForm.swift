//
//  SegmentedChoiceForm.swift
//  BelloHub
//

import SwiftUI

/// The forms a `SegmentedChoiceRow` may take, in the order it tries them, and the text sizes its one row tries (SEG-1
/// D113, D136). The rule is pure so it is tested without a view.
///
/// 1. The system segments, while every word fits its 13 pt segment; never at the accessibility sizes, where those
///    words would stay small while she asked for large text.
/// 2. Two to four options: one row of equal cells (`SegmentGrid`), always (D136, owner 2026-11-30, IMG_7884: the
///    prototype's single row, not D124's two rows). Its words follow Dynamic Type up to the largest size at which
///    every option fits whole on one line (`textSizes(upTo:)`, largest first); past it they hold that size and the
///    Large Content Viewer shows the option under her finger, as the system tab bar does.
/// 3. More than four options: the menu row. A row of five or more is a form, not a switch (D108 rule 3).
enum SegmentedChoiceForm: Hashable {
    case segments
    case grid(columns: Int, rows: Int)
    case menu

    /// More options than this are a menu.
    static let gridLimit = 4

    static func candidates(optionCount: Int, accessibilitySize: Bool) -> [SegmentedChoiceForm] {
        var forms: [SegmentedChoiceForm] = accessibilitySize ? [] : [.segments]
        if (2...gridLimit).contains(optionCount) {
            forms.append(.grid(columns: optionCount, rows: 1))
        } else {
            forms.append(.menu)
        }
        return forms
    }

    /// The text sizes the one row tries, largest first: her own size, then each smaller one. The first at which every
    /// word fits whole wins; the smallest is the last resort, where a word too long still shrinks rather than wraps.
    static func textSizes(upTo size: DynamicTypeSize) -> [DynamicTypeSize] {
        DynamicTypeSize.allCases.filter { $0 <= size }.reversed()
    }

    /// One try of the one row: its words at `textSize` at most, on one line or wrapping between whole words.
    struct RowTry: Hashable {
        let textSize: DynamicTypeSize
        let wrapsBetweenWords: Bool
        /// The fallback shown when nothing fits; set apart so every try keeps its own identity (`ViewThatFits` stops
        /// the app on two children with one id).
        var isLastResort = false
    }

    /// The tries of the one row, in order: one line at each size from hers down, then wrapping between whole words at
    /// each size (an option of several words, "Fachperson im Gesundheitswesen"), and last one line at the smallest
    /// size, where a word too long shrinks a little.
    static func rowTries(upTo size: DynamicTypeSize) -> [RowTry] {
        let sizes = textSizes(upTo: size)
        return sizes.map { RowTry(textSize: $0, wrapsBetweenWords: false) }
            + sizes.map { RowTry(textSize: $0, wrapsBetweenWords: true) }
            + [RowTry(textSize: .xSmall, wrapsBetweenWords: false, isLastResort: true)]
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
