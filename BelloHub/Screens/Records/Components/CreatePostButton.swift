//
//  CreatePostButton.swift
//  BelloHub
//

import SwiftUI

/// "Create post" under a before and after or a treatment's sessions (D143j). The picture-stack symbol and not the
/// canvas's split square: the split square is Compare's, which sits right beside it.
struct CreatePostButton: View {
    var title: LocalizedStringResource = "recordPhotos.createPost"
    /// What VoiceOver adds after the words, so several of these on one screen are told apart ("Deep cleansing, Dec 2").
    var context: [String] = []
    let identifier: String
    /// A link under a visit's grid, where the result at the top has the button.
    var isLink = false
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: action) {
            // No symbol at the accessibility sizes: its room is what a long word ("perkembangan") needs to stay whole.
            if dynamicTypeSize.isAccessibilitySize {
                Text(title)
            } else {
                Label { Text(title) } icon: { Image(icon: .photoStack) }
            }
        }
        .buttonStyle(isLink ? .belloLink : .belloSecondary)
        .accessibilityLabel(
            Text(verbatim: SpokenLabel.join([title.resolved(in: locale)] + context, locale: locale))
        )
        .accessibilityInputLabels([Text(title)])
        .accessibilityIdentifier(identifier)
    }
}
