//
//  PaperTextLine.swift
//  BelloHub
//

import Foundation

/// One line of text read from a scanned page, where it sits (0 at the top of the page, 1 at the bottom) and how tall it
/// is (a fraction of the page's height). What `PaperTitleRules` picks the title from.
struct PaperTextLine: Equatable, Sendable {
    let text: String
    let top: Double
    let height: Double
}
