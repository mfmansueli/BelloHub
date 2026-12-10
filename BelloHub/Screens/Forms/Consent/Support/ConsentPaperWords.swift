//
//  ConsentPaperWords.swift
//  BelloHub
//

import Foundation

/// The words of a consent read from paper that Vision was not sure of (F5c, D226), with no IO: in a line it read with
/// low confidence, a word its other readings put differently is one to check, with those readings as the fixes. A fix
/// changes only that word where the paper had it; "Keep" leaves the text as it is. Nothing is decided for her and no
/// model is asked (D213): the words stay Vision's until she chooses.
enum ConsentPaperWords {
    /// At most this many fixes are offered for one word.
    static let suggestionCount = 3

    /// The words to check in the kept lines, in reading order, each with its occurrence in the text these lines make.
    static func uncertain(in lines: [FormLayout.Line]) -> [ConsentUncertainWord] {
        var found: [ConsentUncertainWord] = []
        var before = ""
        for line in lines {
            var lineBefore: [String] = []
            for run in line.runs {
                let tokens = run.text.split(whereSeparator: \.isWhitespace).map(String.init)
                let readings = run.confidence < FormLayout.lowConfidence ? alternatives(of: tokens, in: run) : [:]
                for (index, token) in tokens.enumerated() {
                    let word = core(token)
                    if let suggestions = readings[index], !word.isEmpty {
                        let prefix = before + " " + (lineBefore + tokens[..<index]).joined(separator: " ")
                        found.append(ConsentUncertainWord(
                            id: found.count, word: word, suggestions: suggestions,
                            occurrence: ranges(of: word, in: prefix).count
                        ))
                    }
                }
                lineBefore += tokens
            }
            before += " " + line.text
        }
        return found
    }

    /// For each token Vision's other readings put differently, those readings (when they have as many words).
    private static func alternatives(of tokens: [String], in run: FormLayout.Run) -> [Int: [String]] {
        var result: [Int: [String]] = [:]
        for reading in run.alternatives {
            let other = reading.split(whereSeparator: \.isWhitespace).map(String.init)
            guard other.count == tokens.count else { continue }
            for index in tokens.indices {
                let word = core(tokens[index])
                let instead = core(other[index])
                guard !instead.isEmpty, instead != word else { continue }
                var list = result[index] ?? []
                if !list.contains(instead), list.count < suggestionCount { list.append(instead) }
                result[index] = list
            }
        }
        return result
    }

    /// The word without the punctuation around it.
    static func core(_ token: String) -> String {
        token.trimmingCharacters(in: .punctuationCharacters.union(.symbols).union(.whitespaces))
    }

    // MARK: - In the text she edits

    /// The words still to check: not fixed or kept, and still in the text where they were.
    static func pending(
        _ words: [ConsentUncertainWord], in text: String, settled: Set<Int>
    ) -> [ConsentUncertainWord] {
        words.filter { !settled.contains($0.id) && ranges(of: $0.word, in: text).count > $0.occurrence }
    }

    /// The text with that occurrence of the word replaced by her choice.
    static func fixing(_ word: ConsentUncertainWord, with replacement: String, in text: String) -> String {
        let found = ranges(of: word.word, in: text)
        guard found.indices.contains(word.occurrence) else { return text }
        var fixed = text
        fixed.replaceSubrange(found[word.occurrence], with: replacement)
        return fixed
    }

    /// The other words to check after a fix: a later occurrence of the same word is now one earlier.
    static func shifted(
        _ words: [ConsentUncertainWord], afterFixing fixed: ConsentUncertainWord
    ) -> [ConsentUncertainWord] {
        words.map { word in
            guard word.id != fixed.id, word.word == fixed.word, word.occurrence > fixed.occurrence else { return word }
            var moved = word
            moved.occurrence -= 1
            return moved
        }
    }

    /// The words around it in its paragraph, up to four on each side, to show where it is.
    static func context(of word: ConsentUncertainWord, in text: String) -> (before: String, after: String)? {
        let found = ranges(of: word.word, in: text)
        guard found.indices.contains(word.occurrence) else { return nil }
        let range = found[word.occurrence]
        let start = text[..<range.lowerBound].components(separatedBy: "\n").last ?? ""
        let end = text[range.upperBound...].components(separatedBy: "\n").first ?? ""
        let before = start.split(separator: " ").suffix(4).joined(separator: " ")
        let after = end.split(separator: " ").prefix(4).joined(separator: " ")
        let lead = before.isEmpty ? "" : (start.split(separator: " ").count > 4 ? "…" : "") + before + " "
        let tail = after.isEmpty ? "" : (end.hasPrefix(" ") ? " " : "") + after
            + (end.split(separator: " ").count > 4 ? "…" : "")
        return (lead, tail)
    }

    /// Where the word stands alone in the text (not inside another word).
    static func ranges(of word: String, in text: String) -> [Range<String.Index>] {
        let pattern = "(?<![\\p{L}\\p{N}])" + NSRegularExpression.escapedPattern(for: word) + "(?![\\p{L}\\p{N}])"
        guard let expression = try? NSRegularExpression(pattern: pattern) else { return [] }
        return expression.matches(in: text, range: NSRange(text.startIndex..., in: text))
            .compactMap { Range($0.range, in: text) }
    }
}
