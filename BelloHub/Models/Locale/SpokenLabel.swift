//
//  SpokenLabel.swift
//  BelloHub
//

import Foundation

/// Builds the text VoiceOver and a braille display read for an element made of several parts ("Maria Silva",
/// "10:00 to 11:20", "Confirmed"), so every composed label is joined the same way (accessibility-excellence.md
/// section 2.1, "Braille displays"). The visible text may join its parts with " · " and wrap names in bidi isolates;
/// the spoken label never does: a middle dot is read aloud or costs braille cells, and the isolate marks (U+2066 to
/// U+2069) reach the braille line as noise. It joins with the middle separator of the locale's own list format: a
/// comma in most languages, which VoiceOver reads as a pause, and "و" in Arabic, which joins every item of a list.
///
/// It lives in Models, not the design system, because the isolate marks it removes belong to `BidiIsolate`. Durations
/// inside a part come spelled out from `Formatters.spokenDuration(minutes:)` ("1 hour, 20 minutes", not "1 h 20 min",
/// WCAG 3.1.4).
enum SpokenLabel {
    /// The visible separator screens put between parts; never read.
    static let visualSeparator = "·"

    /// `parts` in order, each cleaned, empty or missing ones left out, joined with the locale's separator.
    static func join(_ parts: [String?], locale: Locale) -> String {
        let cleaned = parts.compactMap { $0 }.flatMap(split).map(clean).filter { !$0.isEmpty }
        return cleaned.joined(separator: separator(for: locale))
    }

    /// A single string as it should be spoken: isolate marks, word joiners (`Formatters.unbroken`) and visual
    /// separators out, spaces tidied.
    static func clean(_ text: String) -> String {
        BidiIsolate.strip(text)
            .replacingOccurrences(of: "\u{2060}", with: "")
            .replacingOccurrences(of: visualSeparator, with: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }

    /// The separator between two items of a list in `locale`: the middle pattern of its list format, never the last
    /// one (which says "and" in most languages), so "a, b, c" in English and German.
    static func separator(for locale: Locale) -> String {
        let first = "\u{E000}"
        let second = "\u{E001}"
        let formatted = BidiIsolate.strip(
            [first, second, "\u{E002}", "\u{E003}"].formatted(.list(type: .and, width: .narrow).locale(locale))
        )
        guard let start = formatted.range(of: first)?.upperBound, let end = formatted.range(of: second)?.lowerBound,
              start <= end else { return ", " }
        let middle = String(formatted[start..<end])
        return middle.isEmpty ? ", " : middle
    }

    /// A part made of visible pieces joined by " · " becomes several parts.
    private static func split(_ part: String) -> [String] {
        part.components(separatedBy: " \(visualSeparator) ")
    }
}
