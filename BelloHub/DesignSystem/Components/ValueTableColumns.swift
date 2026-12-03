//
//  ValueTableColumns.swift
//  BelloHub
//

import SwiftUI

/// The columns of a two-column table, measured once for all its rows (`ValueTableLayout`).
struct ValueTableColumns: Equatable {
    /// The label column: the design's width, or the longest word of any label.
    let label: CGFloat
    /// The longest word of any value: what the second column must hold.
    let value: CGFloat
    /// One column at the accessibility text sizes.
    let alwaysStacks: Bool

    init(label: CGFloat, value: CGFloat, alwaysStacks: Bool) {
        self.label = label
        self.value = value
        self.alwaysStacks = alwaysStacks
    }

    /// `width`: the label column of the design, scaled with the text.
    init(
        labels: [String], values: [String], width: CGFloat, labelFont: TypographyToken, valueFont: TypographyToken,
        dynamicTypeSize: DynamicTypeSize, legibilityWeight: LegibilityWeight?
    ) {
        func widest(_ texts: [String], _ font: TypographyToken) -> CGFloat {
            font.widestWord(
                of: texts.flatMap(WordFitLayout.words(of:)), at: dynamicTypeSize, legibilityWeight: legibilityWeight
            )
        }
        self.init(
            label: max(width, widest(labels, labelFont)), value: widest(values, valueFont),
            alwaysStacks: dynamicTypeSize.isAccessibilitySize
        )
    }

    /// Whether a table this wide has room for one column only.
    func stacks(in width: CGFloat, spacing: CGFloat) -> Bool {
        alwaysStacks || width < label + spacing + value
    }
}
