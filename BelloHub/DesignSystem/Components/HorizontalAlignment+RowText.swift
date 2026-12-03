//
//  HorizontalAlignment+RowText.swift
//  BelloHub
//

import SwiftUI

extension HorizontalAlignment {
    private enum RowText: AlignmentID {
        static func defaultValue(in context: ViewDimensions) -> CGFloat { context[.leading] }
    }

    /// Where the words of a row start, after its leading picture. A guide of its own, because the initials of an avatar
    /// also set the list's separator guide and a stack blends the guides of its children.
    static let rowText = HorizontalAlignment(RowText.self)
}
