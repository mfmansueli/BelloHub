//
//  QuickReplyWords.swift
//  BelloHub
//

import Foundation

/// The words in curly braces as she reads and types them, in her language (`{Nome}`), and as a message keeps them
/// (`{name}`). Only what is on screen changes: the stored text, the built-in replies of every language, the renderer
/// and another iPhone with another language all keep the same tokens. Pure.
enum QuickReplyWords {
    /// What stands between two braces on one line, whatever the alphabet.
    private static var pattern: Regex<(Substring, Substring)> { /\{([^{}\n]+)\}/ }

    /// A stored text with its words in her language. A word the app does not know stays as she wrote it.
    static func shown(_ text: String, in locale: Locale) -> String {
        replacing(in: text) { word in
            QuickReplyVariable(rawValue: word).map { "{\($0.label(in: locale))}" }
        }
    }

    /// What she typed with its words as a message keeps them: the word in her language or the token itself, whatever
    /// its capitals, accents and the spaces around it. A word the app does not know stays as she wrote it.
    static func stored(_ text: String, in locale: Locale) -> String {
        let known = QuickReplyVariable.allCases.map { (token: $0.token, label: folded($0.label(in: locale))) }
        return replacing(in: text) { word in
            let typed = folded(word)
            let same = QuickReplyVariable.allCases.first { folded($0.rawValue) == typed }
            return same?.token ?? known.first { $0.label == typed }?.token
        }
    }

    // MARK: - Private

    private static func replacing(in text: String, with token: (String) -> String?) -> String {
        var result = ""
        var cursor = text.startIndex
        for match in text.matches(of: pattern) {
            result += text[cursor..<match.range.lowerBound]
            result += token(String(match.output.1)) ?? String(text[match.range])
            cursor = match.range.upperBound
        }
        return result + text[cursor...]
    }

    /// Without capitals and accents, the same way in every language (a Turkish phone must still read "{TIME}").
    private static func folded(_ word: String) -> String {
        word.trimmingCharacters(in: .whitespaces)
            .folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    }
}
