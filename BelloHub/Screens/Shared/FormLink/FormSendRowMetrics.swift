//
//  FormSendRowMetrics.swift
//  BelloHub
//

import CoreGraphics

/// The size of a send row's mark, and where the card's dividers start: at the words.
enum FormSendRowMetrics {
    static let mark: CGFloat = 22
    static let dividerInset = Spacing.md + mark + Spacing.row
}
