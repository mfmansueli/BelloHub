//
//  PersonRowMetrics.swift
//  BelloHub
//

import SwiftUI

/// The room a row of a list of people takes (D160, canvas ideias-2026-12, option 2A): the rows looked piled up.
enum PersonRowMetrics {
    /// The round picture.
    static let picture: CGFloat = 52
    /// Between the picture and the words.
    static let gap: CGFloat = 14
    /// Between the name and the lines under it.
    static let lineGap: CGFloat = 3
    /// Above and below the row's content.
    static let verticalPadding: CGFloat = 14
    static let minHeight: CGFloat = 80
    /// Where a card's dividers start: at the name.
    static let dividerInset = Spacing.md + picture + gap
    /// The row brings its own room above and below, so a native list adds none.
    static let listInsets = EdgeInsets(top: 0, leading: Spacing.md, bottom: 0, trailing: Spacing.md)
}
