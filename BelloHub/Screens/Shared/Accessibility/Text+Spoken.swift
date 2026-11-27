//
//  Text+Spoken.swift
//  BelloHub
//

import SwiftUI

extension Text {
    /// A line shown as written, " · " and bidi isolates included, and read by VoiceOver and braille through
    /// `SpokenLabel`: the parts joined with the language's own pause (a comma; "و" in Arabic) and the isolate marks
    /// out. A card that combines its texts into one element reads each child's label, so the card's label comes out
    /// clean too.
    init(spoken visible: String, locale: Locale) {
        self = Text(verbatim: visible)
            .accessibilityLabel(Text(verbatim: SpokenLabel.join([visible], locale: locale)))
    }

    /// A line shown as written whose spoken form says some parts differently: a duration shown "60 min" is read
    /// "60 minutes" (`Formatters.spokenDuration`, WCAG 3.1.4). `parts` go through `SpokenLabel.join`.
    init(verbatim visible: String, spokenAs parts: [String?], locale: Locale) {
        self = Text(verbatim: visible)
            .accessibilityLabel(Text(verbatim: SpokenLabel.join(parts, locale: locale)))
    }

    /// The same for a catalog string with arguments: the system wraps each argument in isolates in right-to-left
    /// languages, and the visible text keeps them.
    init(spoken resource: LocalizedStringResource, locale: Locale) {
        self.init(spoken: resource.resolved(in: locale), locale: locale)
    }
}
