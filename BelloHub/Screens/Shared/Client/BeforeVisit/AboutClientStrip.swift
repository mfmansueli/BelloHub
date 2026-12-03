//
//  AboutClientStrip.swift
//  BelloHub
//

import SwiftUI

/// The client at the top of the visit form: what to be careful about and what to remember, in three lines. It opens
/// everything about the client over the form, to read; the draft stays where it is.
struct AboutClientStrip: View {
    let firstName: String
    let summary: BeforeVisitSummary
    let onOpen: () -> Void
    var identifier = "visitForm.client"
    @Environment(\.locale) private var locale

    static let maxLines = 3

    private var lines: [String] { summary.brief(limit: Self.maxLines, in: locale) }

    private var title: LocalizedStringResource {
        LocalizedStringResource("clientRecord.about.title", defaultValue: "About \(firstName)")
    }

    var body: some View {
        Button(action: onOpen) {
            ListRowContent(title: Text(title.localized(in: locale)), accessories: [.chevron]) {
                Image(icon: .user).iconFont(20).foregroundStyle(Palette.ink).accessibilityHidden(true)
            } details: {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                        self.line(
                            line, isAlert: index == 0 && summary.startsWithAlert, isCareful: index < summary.briefAlerts
                        )
                    }
                    if lines.isEmpty {
                        Text(spoken: LocalizedStringResource(
                            "beforeVisit.nothingAbout", defaultValue: "Nothing noted about \(firstName) yet."
                        ), locale: locale)
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink2)
                    }
                }
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .belloCard()
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("clientRecord.about.readOnly"))
        .accessibilityIdentifier(identifier)
    }

    /// The first warning in red, the others in ink, what to remember quieter.
    private func line(_ text: String, isAlert: Bool, isCareful: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            if isAlert {
                Image(icon: .alert).iconFont(12, weight: .semibold).accessibilityHidden(true)
            }
            Text(spoken: text, locale: locale)
                .font(isAlert ? Typography.metaStrong : Typography.meta)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(isAlert ? Palette.coralText : isCareful ? Palette.ink : Palette.ink2)
    }
}
