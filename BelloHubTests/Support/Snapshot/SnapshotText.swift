//
//  SnapshotText.swift
//  BelloHubTests
//

import CoreGraphics
import Foundation

/// One `Text` as the snapshot harness found it drawn: its lines in the component's coordinates (origin at the
/// component's top leading corner as drawn, left to right in every language), whether SwiftUI cut it with an
/// ellipsis, and the words a line break split.
struct SnapshotText: Sendable, Equatable {
    /// A word a line break cut, "Termin|erinnerung", and its whole width in its font.
    struct BrokenWord: Sendable, Equatable {
        let word: String
        let width: CGFloat
    }

    /// Its place among the component's texts, for a name when its words cannot be read.
    let index: Int
    /// What it shows, or nil when the layout could not be read (`SnapshotTextReader`).
    let string: String?
    /// Each line's typographic box (ascent plus descent, as wide as its glyphs).
    let lines: [CGRect]
    /// `Text.Layout.isTruncated`: SwiftUI drew an ellipsis instead of the end.
    let isTruncated: Bool
    /// Words a line break cut in two.
    let brokenWords: [BrokenWord]

    var frame: CGRect {
        lines.reduce(CGRect.null) { $0.union($1) }
    }

    /// How a finding names it: its first words, quoted, or its place.
    var name: String {
        guard let string, !string.isEmpty else { return "text #\(index)" }
        let oneLine = string.replacingOccurrences(of: "\n", with: " ")
        return oneLine.count > 60 ? "“\(oneLine.prefix(57))…”" : "“\(oneLine)”"
    }
}
