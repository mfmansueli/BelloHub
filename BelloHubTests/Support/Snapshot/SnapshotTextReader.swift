//
//  SnapshotTextReader.swift
//  BelloHubTests
//

import SwiftUI
import UIKit

/// Reads the characters behind a `Text.Layout`. SwiftUI's layout gives lines, runs, glyph boxes and character
/// indices, but not the characters; on iOS 26 each line wraps a TextKit 2 `NSTextLineFragment`, whose attributed
/// string and character range say which words the line holds. It is reached through `Mirror`, so an iOS that stores
/// its lines another way makes the reader answer nil: findings then name a text by its place ("text #3") and the
/// broken-word check skips, while truncation (`Text.Layout.isTruncated`), overlaps and the width checks, which use
/// public API only, keep working. `SnapshotHarnessTests` fails the day the reader stops reading.
enum SnapshotTextReader {
    /// One line: the paragraph it belongs to (with its fonts) and its range in it (UTF-16, as TextKit counts).
    struct Line {
        let attributed: NSAttributedString
        let range: NSRange

        var paragraph: NSString { attributed.string as NSString }
    }

    /// The lines of `layout` with their paragraphs, or nil when a line could not be read.
    static func lines(of layout: Text.Layout) -> [Line]? {
        var lines: [Line] = []
        for line in layout {
            guard let fragment = fragment(in: line, depth: 0) else { return nil }
            lines.append(Line(attributed: fragment.attributedString, range: fragment.characterRange))
        }
        return lines
    }

    /// The words the lines show, each paragraph once, without the ellipsis of a cut line.
    static func string(of lines: [Line]) -> String {
        var paragraphs: [NSString] = []
        for line in lines where !(paragraphs.last?.isEqual(line.paragraph) ?? false) {
            paragraphs.append(line.paragraph)
        }
        return paragraphs.map { String($0) }.joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The words a line break cuts: a line that ends on a letter or digit whose next line, in the same paragraph,
    /// starts with one. A break at a space, a hyphen, a soft hyphen (U+00AD, where a translator allows one) or a
    /// slash is not a cut. Each comes with its width in its own font, which says whether any layout could hold it.
    static func brokenWords(in lines: [Line]) -> [SnapshotText.BrokenWord] {
        zip(lines, lines.dropFirst()).compactMap { line, next in
            let paragraph = line.paragraph
            let end = NSMaxRange(line.range)
            guard next.range.location == end, paragraph.isEqual(next.paragraph), end > 0, end < paragraph.length,
                  isWordCharacter(paragraph.character(at: end - 1)),
                  isWordCharacter(paragraph.character(at: end)) else { return nil }
            let range = wordRange(around: end, in: paragraph)
            let head = paragraph.substring(with: NSRange(location: range.location, length: end - range.location))
            let tail = paragraph.substring(with: NSRange(location: end, length: NSMaxRange(range) - end))
            return SnapshotText.BrokenWord(
                word: "\(head)|\(tail)", width: line.attributed.attributedSubstring(from: range).size().width
            )
        }
    }

    // MARK: - Private

    private static func fragment(in value: Any, depth: Int) -> NSTextLineFragment? {
        if let fragment = value as? NSTextLineFragment { return fragment }
        guard depth < 5 else { return nil }
        for child in Mirror(reflecting: value).children {
            if let found = fragment(in: child.value, depth: depth + 1) { return found }
        }
        return nil
    }

    private static func isWordCharacter(_ unit: unichar) -> Bool {
        guard let scalar = Unicode.Scalar(unit) else { return false }
        return CharacterSet.alphanumerics.contains(scalar)
    }

    /// The whole word around a break.
    private static func wordRange(around index: Int, in paragraph: NSString) -> NSRange {
        var start = index
        while start > 0, isWordCharacter(paragraph.character(at: start - 1)) { start -= 1 }
        var end = index
        while end < paragraph.length, isWordCharacter(paragraph.character(at: end)) { end += 1 }
        return NSRange(location: start, length: end - start)
    }
}
