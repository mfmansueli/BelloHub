//
//  SegmentedChoiceForm.swift
//  BelloHub
//

/// The forms a `SegmentedChoiceRow` may take, in the order it tries them: the first whose words all fit whole at the
/// width it has wins (SEG-1 D113, SEG-2 D124). The rule is pure so it is tested without a view.
///
/// 1. The system segments, while every word fits its 13 pt segment; never at the accessibility sizes, where those
///    words would stay small while she asked for large text.
/// 2. The segment grid (`SegmentGrid`), for two to four options: at the accessibility sizes first in one row, then in
///    two rows (2 x 2 for four, 2 + 1 for three, one above the other for two). A switch keeps every option in sight.
/// 3. The menu row: for more than four options, or when even two rows cannot hold a word whole (AX5 in a long
///    language).
enum SegmentedChoiceForm: Hashable {
    case segments
    case grid(columns: Int, rows: Int)
    case menu

    /// More options than this are a menu: a grid of five or more reads as a form, not a switch.
    static let gridLimit = 4

    static func candidates(optionCount: Int, accessibilitySize: Bool) -> [SegmentedChoiceForm] {
        var forms: [SegmentedChoiceForm] = accessibilitySize ? [] : [.segments]
        if (2...gridLimit).contains(optionCount) {
            let twoRows = SegmentGridLayout.columnsForTwoRows(count: optionCount)
            if accessibilitySize, twoRows < optionCount {
                forms.append(.grid(columns: optionCount, rows: 1))
            }
            forms.append(.grid(columns: twoRows, rows: SegmentGridLayout.rows(count: optionCount, columns: twoRows)))
        }
        forms.append(.menu)
        return forms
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
