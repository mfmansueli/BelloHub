//
//  SnapshotLayoutCheck.swift
//  BelloHubTests
//

import CoreGraphics

/// The layout rules a drawn component is held to, on what `SnapshotRenderer` read off it. Pure, so each rule is
/// tested on made-up boxes (`SnapshotLayoutCheckTests`).
///
/// Why these measures: SwiftUI publishes every drawn text's final layout (`Text.LayoutKey`) with
/// `Text.Layout.isTruncated`, which is the renderer's own answer to "did this text fit", where comparing a text's
/// ideal size with its laid-out size guesses (a text that wraps to two lines is smaller in width and fine; a text
/// one point too narrow can still fit). The same layouts carry each line's box, which gives the overlaps and the
/// edges; the words behind the lines give the cut words.
enum SnapshotLayoutCheck {
    /// Boxes that touch or cross by less than this are fine: typographic boxes (ascent plus descent) of stacked lines
    /// can meet by a fraction of a point, and an accent can stand a little above its box.
    static let tolerance: CGFloat = 1.5

    static func defects(texts: [SnapshotText], contentSize: CGSize, width: CGFloat) -> [SnapshotDefect] {
        var defects: [SnapshotDefect] = []
        if contentSize.width > width + tolerance {
            defects.append(SnapshotDefect(
                kind: .widerThanWidth(contentSize.width), subject: "the component", indices: [],
                rects: [CGRect(origin: .zero, size: contentSize)]
            ))
        }
        // An empty text has no line, and so no box to hold to anything.
        let drawn = texts.filter { !$0.frame.isNull }
        for text in drawn {
            let mark = { (kind: SnapshotDefect.Kind) in
                SnapshotDefect(kind: kind, subject: text.name, indices: [text.index], rects: [text.frame])
            }
            if text.isTruncated { defects.append(mark(.truncated)) }
            defects += text.brokenWords.map { broken in
                broken.width > width ? mark(.wordTooLong(broken.word, broken.width)) : mark(.brokenWord(broken.word))
            }
            if text.frame.minX < -tolerance || text.frame.maxX > width + tolerance {
                defects.append(mark(.outsideWidth))
            }
        }
        let seen = drawn.filter { !isMeasure($0, among: drawn) }
        for (offset, text) in seen.enumerated() {
            for other in seen.dropFirst(offset + 1) where overlaps(text, other) {
                defects.append(SnapshotDefect(
                    kind: .overlap(other.name), subject: text.name, indices: [text.index, other.index],
                    rects: [text.frame, other.frame]
                ))
            }
        }
        return defects
    }

    /// A hidden copy of one word, which `WordFitLayout` puts behind the label it measures and the reader counts as drawn:
    /// one word on one line, at the top of a text before it that has that word. Only overlaps leave it out.
    static func isMeasure(_ text: SnapshotText, among texts: [SnapshotText]) -> Bool {
        guard let word = text.string, text.lines.count == 1, !word.contains(where: \.isWhitespace) else { return false }
        return texts.contains { label in
            guard label.index < text.index, let string = label.string else { return false }
            return abs(label.frame.minY - text.frame.minY) <= tolerance && label.frame.intersects(text.frame)
                && string.split(whereSeparator: \.isWhitespace).contains { $0 == word }
        }
    }

    /// Whether two texts' lines cross by more than the tolerance both ways. The same words in the same place are one
    /// text drawn twice (a control and its label), not an overlap.
    static func overlaps(_ text: SnapshotText, _ other: SnapshotText) -> Bool {
        if text.string != nil, text.string == other.string, text.frame == other.frame { return false }
        return text.lines.contains { line in
            other.lines.contains { otherLine in
                let crossing = line.intersection(otherLine)
                return !crossing.isNull && crossing.width > tolerance && crossing.height > tolerance
            }
        }
    }
}
