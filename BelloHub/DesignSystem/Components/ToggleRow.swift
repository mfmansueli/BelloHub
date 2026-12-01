//
//  ToggleRow.swift
//  BelloHub
//

import SwiftUI

/// A row with a title, an optional line under it and the system switch. The switch is the native one, tinted sage,
/// so VoiceOver, Switch Control and Dynamic Type all behave as in Settings.
struct ToggleRow: View {
    let title: String
    var subtitle: String?
    @Binding var isOn: Bool
    var identifier: String?
    /// The title as VoiceOver and braille read it, when it differs from what is shown: a title built from a catalog
    /// string with arguments keeps its bidi isolates on screen, and the caller passes it without them.
    var spokenTitle: String?
    /// The same for the line under it (the patch-test hours on the service form, AUD-2).
    var spokenSubtitle: String?
    /// A sage tile before the words, as in a settings list (the booking page switch, the Apple Calendar switch). Hidden
    /// at the accessibility sizes, where the words need the width more than a decoration does.
    var icon: Icon?
    /// False when the row sits in a card or a stack that already pads its content, so the words line up with what is
    /// above and under them instead of starting a second inset in.
    var insetsContent = true

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        arranged
            .tint(Palette.sage)
        .padding(.horizontal, insetsContent ? Spacing.md : 0)
        .padding(.vertical, Spacing.sm)
        .frame(minHeight: 52)
        .accessibilityIdentifier(identifier ?? "")
    }

    /// At the accessibility sizes the switch goes under the words, so a long title never breaks inside a word beside
    /// it (D139m); the switch keeps the words as its label for VoiceOver. Its label is spoken only, not a hidden copy
    /// of the words: a label the switch never draws was measured against the switch's own frame and read as clipped
    /// text at AX5 (Audit 2026-12-01, the credentials switch).
    @ViewBuilder
    private var arranged: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                words.accessibilityHidden(true)
                Toggle(isOn: $isOn) { EmptyView() }
                    .labelsHidden()
                    .accessibilityLabel(Text(verbatim: [spokenTitle ?? title, spokenSubtitle ?? subtitle]
                        .compactMap { $0 }.joined(separator: ", ")))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            Toggle(isOn: $isOn) {
                HStack(spacing: Spacing.row) {
                    if let icon { IconTile(icon: icon, tint: .sage).accessibilityHidden(true) }
                    words
                }
            }
        }
    }

    /// Each line takes the height it needs: beside the switch a two-line line under the title was given one line's
    /// height and read as clipped text (Audit 2026-12-01, record fields and credentials).
    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            titleText
                .font(isOn ? Typography.bodyStrong : Typography.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            if let subtitle {
                subtitleText(subtitle).font(Typography.meta).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var titleText: Text {
        guard let spokenTitle else { return Text(verbatim: title) }
        return Text(verbatim: title).accessibilityLabel(Text(verbatim: spokenTitle))
    }

    private func subtitleText(_ subtitle: String) -> Text {
        guard let spokenSubtitle else { return Text(verbatim: subtitle) }
        return Text(verbatim: subtitle).accessibilityLabel(Text(verbatim: spokenSubtitle))
    }
}
