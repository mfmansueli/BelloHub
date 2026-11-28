//
//  SectionHeader.swift
//  BelloHub
//

import SwiftUI

/// Sentence-case title (20/600) with an optional trailing action (14/600, `roseText`).
/// 30 pt above and 12 pt below; the heading trait makes it a VoiceOver rotor stop. The title and the action share the
/// line only while both fit whole; otherwise the action goes under the title (`LabelValueLayout`, ROW-1).
struct SectionHeader: View {
    let title: LocalizedStringKey
    var actionTitle: LocalizedStringResource?
    var action: (() -> Void)?
    /// The action's identifier, for the UI tests and the audits.
    var actionIdentifier: String?

    var body: some View {
        LabelValueLayout {
            Text(title)
                .font(Typography.section)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let actionTitle, let action {
                Button(action: action) { Text(actionTitle) }
                    .buttonStyle(.belloLink)
                    .accessibilityIdentifier(actionIdentifier ?? "")
            }
        }
        .padding(.top, Spacing.section)
        .padding(.bottom, Spacing.row)
    }
}
