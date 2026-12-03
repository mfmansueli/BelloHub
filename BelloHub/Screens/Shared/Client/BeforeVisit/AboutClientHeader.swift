//
//  AboutClientHeader.swift
//  BelloHub
//

import SwiftUI

/// The client at the top of the visit form (D163, R7): the face, the name in the brand's letters with the service under
/// it (`pills`), and below what to be careful about in red and what to remember, in three lines. Those open everything
/// about the client over the form, to read; the draft stays where it is.
struct AboutClientHeader<Pills: View>: View {
    let name: String
    let firstName: String
    /// Nil where there is no vault to read a face from (previews).
    var ownerID: UUID?
    let summary: BeforeVisitSummary
    let onOpen: () -> Void
    @ViewBuilder let pills: Pills

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private static var maxLines: Int { 3 }
    private static var face: CGFloat { 60 }

    private var lines: [String] { summary.brief(limit: Self.maxLines, in: locale) }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            HStack(alignment: .top, spacing: Spacing.row) {
                // At the largest sizes the words need the whole width; the name says who it is.
                if !dynamicTypeSize.isAccessibilitySize {
                    PhotoAvatar(name: name, ownerID: ownerID, size: Self.face)
                        .fixedAvatarText()
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(verbatim: name)
                        .font(Typography.title)
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    pills
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(action: onOpen) { notes }
                .buttonStyle(.belloRow)
                .accessibilityElement(children: .combine)
                .accessibilityHint(Text("clientRecord.about.readOnly"))
                .accessibilityIdentifier("visitForm.client")
        }
    }

    private var notes: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            ForEach(Array(lines.enumerated()), id: \.offset) { index, line in
                self.line(line, isAlert: index == 0 && summary.startsWithAlert, isCareful: index < summary.briefAlerts)
            }
            if lines.isEmpty {
                Text(spoken: LocalizedStringResource(
                    "beforeVisit.nothingAbout", defaultValue: "Nothing noted about \(firstName) yet."
                ), locale: locale)
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
            }
        }
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .contentShape(Rectangle())
    }

    /// The first warning in red, the others in ink, what to remember quieter.
    private func line(_ text: String, isAlert: Bool, isCareful: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
            if isAlert {
                Image(icon: .alert).iconFont(14, weight: .semibold).accessibilityHidden(true)
            }
            Text(spoken: text, locale: locale)
                .font(isAlert ? Typography.metaStrong : Typography.meta)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(isAlert ? Palette.coralText : isCareful ? Palette.ink : Palette.ink2)
    }
}
