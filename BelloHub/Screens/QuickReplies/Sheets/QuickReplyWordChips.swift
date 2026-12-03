//
//  QuickReplyWordChips.swift
//  BelloHub
//

import SwiftUI

/// The chips that add a word in curly braces to a message, each named in her language (`QuickReplyVariable.label`).
/// Identifiers: `quickReplyEditor.word.<word>`.
struct QuickReplyWordChips: View {
    let onAdd: (QuickReplyVariable) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
            ForEach(QuickReplyVariable.allCases) { variable in
                let label = variable.label(in: locale)
                Button { onAdd(variable) } label: { Text(verbatim: label) }
                    .buttonStyle(.belloChip(selected: false))
                    .accessibilityHint(Text(LocalizedStringResource(
                        "quickReplies.editor.insertHint", defaultValue: "Adds \(label) to the message."
                    )))
                    .accessibilityIdentifier("quickReplyEditor.word.\(variable.rawValue)")
            }
        }
    }
}

#Preview {
    QuickReplyWordChips { _ in }
        .padding()
}
