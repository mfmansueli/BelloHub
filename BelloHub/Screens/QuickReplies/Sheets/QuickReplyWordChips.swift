//
//  QuickReplyWordChips.swift
//  BelloHub
//

import SwiftUI

/// The chips that add a word in curly braces to a message (MR-G4): "+ Client name", "+ Date", … They add, they do
/// not choose, so they stay capsules. The words without a "+" label of their own get one around their name in her
/// language (`QuickReplyVariable.label`), so every chip reads the same. Identifiers: `quickReplyEditor.word.<word>`.
struct QuickReplyWordChips: View {
    let onAdd: (QuickReplyVariable) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
            ForEach(QuickReplyVariable.allCases) { variable in
                let label = variable.label(in: locale)
                // Spoken without the isolates around the word (ar, W8 audit).
                Button { onAdd(variable) } label: {
                    Text(spoken: insertTitle(variable) ?? addTitle(label), locale: locale)
                }
                    .buttonStyle(.belloChip(selected: false))
                    .accessibilityHint(Text(LocalizedStringResource(
                        "quickReplies.editor.insertHint", defaultValue: "Adds \(label) to the message."
                    )))
                    .accessibilityIdentifier("quickReplyEditor.word.\(variable.rawValue)")
            }
        }
    }
}

extension QuickReplyWordChips {
    /// "+ Client name": the insert buttons of the canvas; nil for the words that keep their own name.
    private func insertTitle(_ variable: QuickReplyVariable) -> String? {
        let key: String.LocalizationValue? = switch variable {
        case .name: "quickReplies.insert.clientName"
        case .date: "quickReplies.insert.date"
        case .time: "quickReplies.insert.time"
        case .service: "quickReplies.insert.service"
        case .link: "quickReplies.insert.link"
        default: nil
        }
        return key.map { LocalizedStringResource($0).resolved(in: locale) }
    }

    /// "+ Address": the same "+" for the words that have no insert title of their own.
    private func addTitle(_ label: String) -> String {
        LocalizedStringResource("quickReplies.insert.word", defaultValue: "+ \(label)").resolved(in: locale)
    }
}

#Preview {
    QuickReplyWordChips { _ in }
        .padding()
}
