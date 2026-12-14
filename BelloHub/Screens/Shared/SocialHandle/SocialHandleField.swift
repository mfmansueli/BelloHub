//
//  SocialHandleField.swift
//  BelloHub
//

import SwiftUI

/// The field for her @ on social media (D143o), in Account and in the post editor's sheet.
struct SocialHandleField: View {
    @Binding var text: String
    let identifier: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            BelloTextField(
                title: "socialHandle.title", text: $text, prompt: "socialHandle.prompt", errorMessage: error,
                // Names are not words: no autocorrection and no capital letter.
                isSensitive: true, identifier: identifier
            )
            FooterNote(text: "socialHandle.note", icon: .info)
        }
    }

    private var error: LocalizedStringKey? { Self.error(for: text) }

    /// What is wrong with the typed @, in words; nil when it can be saved. Account's inline row says it too.
    static func error(for text: String) -> LocalizedStringKey? {
        switch SocialHandle.issue(text) {
        case .characters: "socialHandle.error.characters"
        case .tooLong: "socialHandle.error.tooLong"
        case nil: nil
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var text = "@studiomarina"
    SocialHandleField(text: $text, identifier: "preview.handle")
        .padding()
        .background(Palette.bg)
}
#endif
