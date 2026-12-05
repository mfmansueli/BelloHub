//
//  ClientCoverNotices.swift
//  BelloHub
//

import SwiftUI

/// The notices under the cover, two at most (C5): her allergies and sensitivities in one red line that opens About, and
/// one amber line when something new arrived. Everything else to remember is in About.
struct ClientCoverNotices: View {
    let important: ImportantToKnow
    let news: ClientNews.Line?
    let formatters: Formatters
    let now: Date
    let onOpenAbout: () -> Void
    let onOpenNews: (ClientNews.Line) -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            if let line = important.line(in: locale) { careLine(line) }
            if let news {
                ClientNewsLine(line: news, formatters: formatters, now: now) { onOpenNews(news) }
            }
        }
    }

    private func careLine(_ line: String) -> some View {
        Button(action: onOpenAbout) {
            Label {
                // Spoken too: the system exposes the label's text as its own element, isolates and " · " included.
                Text(spoken: line, locale: locale)
                    .font(Typography.metaStrong)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(icon: .alert).iconFont(15, weight: .semibold)
            }
            .foregroundStyle(Palette.coralText)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        // Joined like the visible line's own spoken text, so the words shown are in the name (Arabic joins with "و").
        .accessibilityLabel(Text(verbatim: SpokenLabel.join([important.fullLine(in: locale) ?? line], locale: locale)))
        .accessibilityIdentifier("clientProfile.summary.important")
    }
}
