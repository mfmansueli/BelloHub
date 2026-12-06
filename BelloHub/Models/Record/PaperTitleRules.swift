//
//  PaperTitleRules.swift
//  BelloHub
//

import Foundation

/// Which line of a scanned sheet is its title (D188 H2.4): among the lines in the top part of the page that read as
/// words, the tallest; at the same height, the higher one. A title is short: a long line is a sentence of the text.
/// Pure, so it is tested with lines and no camera.
enum PaperTitleRules {
    /// Lines below this part of the page are the text, not its title.
    static let titleZone = 0.4
    static let minimumLetters = 3
    static let maximumLength = 80

    static func title(from lines: [PaperTextLine]) -> String? {
        let candidates = lines.compactMap { line -> (PaperTextLine, String)? in
            let text = cleaned(line.text)
            guard line.top <= titleZone, text.count <= maximumLength,
                  text.unicodeScalars.filter(CharacterSet.letters.contains).count >= minimumLetters
            else { return nil }
            return (line, text)
        }
        return candidates.max { lhs, rhs in
            // Heights within 10% of each other count as the same size: then the higher line wins.
            if abs(lhs.0.height - rhs.0.height) > max(lhs.0.height, rhs.0.height) * 0.1 {
                return lhs.0.height < rhs.0.height
            }
            return lhs.0.top > rhs.0.top
        }?.1
    }

    /// One line, single spaces, no leading or trailing marks; a title in capitals reads as a sentence-case name.
    static func cleaned(_ text: String) -> String {
        let words = text.split(whereSeparator: \.isWhitespace).joined(separator: " ")
            .trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        guard words == words.uppercased(), words != words.lowercased() else { return words }
        return words.prefix(1).uppercased() + words.dropFirst().lowercased()
    }
}
