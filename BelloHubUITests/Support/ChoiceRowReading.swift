//
//  ChoiceRowReading.swift
//  BelloHubUITests
//

import XCTest

/// What Vision read in one choice row (`ChoiceRow`: a title, the value she chose and the chevron), measured against
/// the owner's rule of 2026-11-28: every word on screen; title and value each on one line, side by side, when both fit
/// on one line; the value under the title when they do not. The row reads as one element whose label is the title and
/// the value, so the words come from the screenshot (`ScreenText`) and the label says which words to expect.
struct ChoiceRowReading: CustomStringConvertible {
    let titleWords: [ScreenText.Word]
    let valueWords: [ScreenText.Word]
    /// Expected words Vision did not find: cut off, hidden or clipped.
    let missing: [String]
    let rowFrame: CGRect
    /// Room for the title and the value on one line: the row less its padding (`Spacing.md` each side), the space
    /// between the two (`Spacing.row`) and the chevron with its space (about 26 pt).
    let room: CGFloat

    init(words: [ScreenText.Word], title: String, label: String, rowFrame: CGRect) {
        let titleTokens = ScreenText.tokens(title)
        var valueTokens = ScreenText.tokens(label)
        for token in titleTokens {
            if let index = valueTokens.firstIndex(of: token) { valueTokens.remove(at: index) }
        }
        var pool = words
        var missing: [String] = []
        func take(_ token: String) -> ScreenText.Word? {
            if let index = pool.firstIndex(where: { $0.folded == token }) { return pool.remove(at: index) }
            // Vision sometimes glues two words ("Brasília·São"): the word that holds it counts.
            if let glued = pool.first(where: { $0.folded.contains(token) }) { return glued }
            missing.append(token)
            return nil
        }
        titleWords = titleTokens.compactMap(take)
        valueWords = valueTokens.compactMap(take)
        self.missing = missing
        self.rowFrame = rowFrame
        room = rowFrame.width - 16 * 2 - 12 - 26
    }

    var titleLines: Int { ScreenText.lineCount(titleWords) }
    var valueLines: Int { ScreenText.lineCount(valueWords) }

    /// The width the title and the value would take on one line: the words of each line, plus a space between lines.
    var oneLineWidth: CGFloat { width(of: titleWords) + 12 + width(of: valueWords) }

    /// Both fit side by side on one line, with a few points to spare for what the reading cannot measure exactly.
    var fitsOnOneLine: Bool { oneLineWidth <= room - 8 }

    /// Every value word starts below every title word.
    var valueIsUnderTitle: Bool {
        guard let titleBottom = titleWords.map(\.frame.maxY).max(), let valueTop = valueWords.map(\.frame.minY).min()
        else { return false }
        return valueTop >= titleBottom - 2
    }

    /// The rule: nothing missing, one line each when they fit, the value under the title when they do not.
    var followsTheRule: Bool {
        guard missing.isEmpty, !titleWords.isEmpty, !valueWords.isEmpty else { return false }
        return fitsOnOneLine ? titleLines == 1 && valueLines == 1 : valueIsUnderTitle
    }

    var description: String {
        let height = Int(rowFrame.height)
        return "row \(Int(rowFrame.width))x\(height) pt (one line is 56 pt); "
            + "title \(titleLines) line(s) \(titleWords); value \(valueLines) line(s) \(valueWords); "
            + "one-line width \(Int(oneLineWidth)) of \(Int(room)) pt (fits: \(fitsOnOneLine)); "
            + "value under title: \(valueIsUnderTitle); missing: \(missing)"
    }

    private func width(of words: [ScreenText.Word]) -> CGFloat {
        guard !words.isEmpty else { return 0 }
        var lines: [[ScreenText.Word]] = []
        for word in words.sorted(by: { $0.frame.midY < $1.frame.midY }) {
            if let last = lines.last?.first, abs(word.frame.midY - last.frame.midY) < max(6, word.frame.height / 2) {
                lines[lines.count - 1].append(word)
            } else {
                lines.append([word])
            }
        }
        let spans = lines.map { line in
            (line.map(\.frame.maxX).max() ?? 0) - (line.map(\.frame.minX).min() ?? 0)
        }
        return spans.reduce(0, +) + CGFloat(lines.count - 1) * 5
    }
}
