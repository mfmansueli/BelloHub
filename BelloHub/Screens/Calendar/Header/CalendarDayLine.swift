//
//  CalendarDayLine.swift
//  BelloHub
//

import SwiftUI

/// The line under the week strip: the day's clients in `ink2`, then what is free in `ink`, so the part she acts
/// on stands out ("4 clients today · free 16:00–18:00"). VoiceOver reads it as one sentence with the language's own
/// pause instead of the dot.
struct CalendarDayLine: View {
    let brief: DayBrief
    let text: DayBriefText

    var body: some View {
        Text(styledLine)
            .font(Typography.meta)
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(Text(verbatim: text.spoken(brief)))
            // The heading of the day: the month above is a button and the title sits in the system bar, so without it
            // a day full of visits gave VoiceOver's heading rotor nothing to land on.
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier("calendar.summary")
    }

    /// The count in `ink2` and the rest in `ink`: two runs of one text, so the line wraps as one sentence.
    private var styledLine: AttributedString {
        let parts = text.parts(brief)
        var line = AttributedString(DayBriefText.unbroken(parts.first ?? ""))
        line.foregroundColor = Palette.ink2
        for part in parts.dropFirst() {
            var separator = AttributedString(" · ")
            separator.foregroundColor = Palette.ink2
            var rest = AttributedString(DayBriefText.unbroken(part))
            rest.foregroundColor = Palette.ink
            line += separator + rest
        }
        return line
    }
}
