//
//  LabelRule.swift
//  BelloHubUITests
//

import Foundation

/// What the label sweep checks in every spoken label of an audited screen (accessibility-excellence.md section 4).
/// VoiceOver, a braille display and Voice Control read the label, not the screen, so each of these is something she
/// hears, feels or has to say that the screen does not show.
enum LabelRule: String, CaseIterable {
    /// A button, link, switch or slider with nothing to say.
    case emptyLabel
    /// An identifier or a catalog key read aloud ("home.greeting"): a missing string or a forgotten label.
    case identifierLike
    /// "·" or "•" between parts: VoiceOver says "dot" or pauses oddly, and a braille line spends cells on it.
    case separator
    /// The bidi isolate marks U+2066 to U+2069 that keep a name or number in order on screen reach the braille line.
    case isolateMarks
    /// An ISO date (2026-11-26), read digit by digit.
    case isoDate
    /// An emoji, read by its Unicode name.
    case emoji
    /// Voice Control matches what she says against the label: a button's label contains the text it shows (WCAG 2.5.3
    /// Label in Name).
    case labelInName
}
