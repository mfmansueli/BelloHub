//
//  FormLayoutText.swift
//  BelloHub
//

import Foundation

/// The small text rules the import shares (form import fidelity, C2): folding for comparisons, whitespace fixed and
/// nothing else, the numbering at a line's start, boxes before options, and the writing direction. Pure.
nonisolated enum FormLayoutText {
    /// Lowercase and without accents, for comparing words in any language.
    static func folded(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    }

    /// The folded words of a text, letters and digits only.
    static func words(of text: String) -> [String] {
        folded(text).split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    /// One space between words, none at the ends; a word broken by a hyphen at a line's end joined again. The words
    /// themselves never change (C2).
    static func spaced(_ text: String) -> String {
        let joined = text.replacingOccurrences(
            of: #"(\p{L})-\s*\n\s*(\p{Ll})"#, with: "$1$2", options: .regularExpression
        )
        return joined.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Lines of one paragraph or question, joined as the words run on.
    static func joined(_ lines: [String]) -> String {
        spaced(lines.joined(separator: "\n"))
    }

    /// Whether the text is written right to left (Arabic, Hebrew).
    static func isRightToLeft(_ text: String) -> Bool {
        let scalars = text.unicodeScalars.filter { CharacterSet.letters.contains($0) }
        guard !scalars.isEmpty else { return false }
        let rtl = scalars.filter { (0x0590...0x08FF).contains($0.value) || (0xFB1D...0xFEFF).contains($0.value) }
        return rtl.count * 2 > scalars.count
    }

    // MARK: - Numbering

    /// "1.", "12)", "2-", "A.", "a)", "١." and "१." at the start of a line.
    private static let numbering = try? NSRegularExpression(
        pattern: #"^\s*(?:\(?([0-9]{1,3}|[٠-٩]{1,3}|[०-९]{1,3})\s*[\.\)\-–:]|\(?([A-Za-z])[\.\)])\s+"#
    )

    /// The line's numbering, if it starts with one: its marker ("1", "A") and the words after it.
    static func numbered(_ line: String) -> (marker: String, rest: String)? {
        let range = NSRange(line.startIndex..., in: line)
        guard let match = numbering?.firstMatch(in: line, range: range),
              let whole = Range(match.range, in: line) else { return nil }
        let markerRange = [1, 2].lazy.compactMap { Range(match.range(at: $0), in: line) }.first
        let marker = markerRange.map { String(line[$0]) } ?? ""
        let rest = String(line[whole.upperBound...]).trimmingCharacters(in: .whitespaces)
        guard rest.contains(where: \.isLetter) else { return nil }
        return (marker, rest)
    }

    /// The text without its numbering.
    static func unnumbered(_ line: String) -> String {
        numbered(line)?.rest ?? line.trimmingCharacters(in: .whitespaces)
    }

    // MARK: - Boxes

    /// Boxes a form prints before or after an option, as PDFs and Vision give them ("☐", "( )", "[ ]", "•", "口").
    static let boxGlyphs: Set<Character> = [
        "☐", "□", "▢", "◻", "❏", "⬜", "☑", "☒", "○", "◯", "❍", "•", "◦", "▫", "■", "口", "◘"
    ]
    private static let boxPattern = #"(?:\(\s*[xX✓✔]?\s*\)|\[\s*[xX✓✔]?\s*\]|[☐□▢◻❏⬜☑☒○◯❍•◦▫■口◘])"#

    /// Whether the run starts with a box: "☐ Yes", "( ) sim".
    static func startsWithBox(_ text: String) -> Bool {
        text.range(of: "^\\s*" + boxPattern, options: .regularExpression) != nil
    }

    /// Whether the text holds two or more boxes ("( ) sim ( ) não").
    static func boxCount(_ text: String) -> Int {
        (try? NSRegularExpression(pattern: boxPattern))?
            .numberOfMatches(in: text, range: NSRange(text.startIndex..., in: text)) ?? 0
    }

    /// The text without its boxes, split where each box was: "( ) sim ( ) não" → ["sim", "não"]; the words before the
    /// first box come first ("Skin: ( ) dry" → ["Skin:", "dry"]).
    static func splitOnBoxes(_ text: String) -> [String] {
        let marker = "\u{1F}"
        return text.replacingOccurrences(of: boxPattern, with: marker, options: .regularExpression)
            .components(separatedBy: marker)
            .map { $0.trimmingCharacters(in: .whitespaces) }
    }

    /// An option as Vision reads it: a box it took for a letter or a mark ("O Si", "Seca O Normal", "L Inchaço",
    /// "fria _] Linha", "| Nariz") is dropped, and the words on each side of it are two options. A mark counts only
    /// before a capital, so "vitamina D" and "3 - Intensa" stay whole.
    static func withoutMisreadBoxes(_ option: String) -> [String] {
        option.replacingOccurrences(
            of: #"(?:^|\s)[O口□○◯](?=\s|$)|(?:^|\s)[L_\]\[|J]{1,2}(?=\s+\p{Lu})"#, with: "\u{1F}",
            options: .regularExpression
        )
            .components(separatedBy: "\u{1F}")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    /// A recognized line with the circles Vision read as letters given back as circles: two or more "O" or "0" at the
    /// end of a table's row ("Tem tatuagem na área? 0 0 O"), and an "O" before a short option ("O Rosto"). An "O" that
    /// starts a sentence ("O frio provoca …") stays a word.
    static func withRecognizedBoxes(_ text: String) -> String {
        var line = text
        if let trailing = line.range(of: #"(?:\s+[Oo0○◯]){2,}\s*$"#, options: .regularExpression) {
            let count = line[trailing].split(whereSeparator: \.isWhitespace).count
            line.replaceSubrange(trailing, with: String(repeating: " ○", count: count))
        }
        if let match = line.range(of: #"^\s*[O0]\s+(?=\p{Lu})"#, options: .regularExpression),
           words(of: String(line[match.upperBound...])).count <= 3, !asks(line) {
            line.replaceSubrange(match, with: "○ ")
        }
        return line
    }

    /// The run without the box before it.
    static func withoutBox(_ text: String) -> String {
        text.replacingOccurrences(of: "^\\s*" + boxPattern + "\\s*", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespaces)
    }

    /// Fill-in blanks ("______", "..........", "__/__/____") are not words.
    static func withoutBlanks(_ text: String) -> String {
        text.replacingOccurrences(of: #"(?:_{1,2}/){2}_{2,4}|[_…]{2,}|\.{4,}"#, with: " ", options: .regularExpression)
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespaces)
    }

    /// Whether the line is only a fill-in blank or lines of them.
    static func isBlankLine(_ text: String) -> Bool {
        !text.contains(where: \.isLetter) && text.contains("_")
    }

    /// The text without one colon at its end: a label's colon belongs to the blank, not to the question.
    static func withoutColon(_ text: String) -> String {
        var trimmed = text.trimmingCharacters(in: .whitespaces)
        while trimmed.hasSuffix(":") || trimmed.hasSuffix("：") { trimmed.removeLast() }
        return trimmed.trimmingCharacters(in: .whitespaces)
    }

    static func isQuestionMark(_ character: Character?) -> Bool {
        character == "?" || character == "？" || character == "؟"
    }

    /// Whether the text asks something: a question mark anywhere, Arabic's included.
    static func asks(_ text: String) -> Bool {
        text.contains { isQuestionMark($0) }
    }

    /// The sentences of a text, each with its end mark.
    static func sentences(_ text: String) -> [String] {
        var sentences: [String] = []
        var current = ""
        for character in text {
            current.append(character)
            if isQuestionMark(character) || character == "." || character == "!" {
                let trimmed = current.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty { sentences.append(trimmed) }
                current = ""
            }
        }
        let rest = current.trimmingCharacters(in: .whitespaces)
        if !rest.isEmpty { sentences.append(rest) }
        return sentences
    }
}
