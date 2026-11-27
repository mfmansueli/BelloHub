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

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                titleText
                    .font(isOn ? Typography.bodyStrong : Typography.body)
                    .foregroundStyle(Palette.ink)
                if let subtitle {
                    subtitleText(subtitle).font(Typography.meta).foregroundStyle(Palette.ink2)
                }
            }
        }
        .tint(Palette.sage)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(minHeight: 52)
        .accessibilityIdentifier(identifier ?? "")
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
