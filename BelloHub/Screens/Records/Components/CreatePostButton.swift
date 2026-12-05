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
    var rank = Rank.secondary
    let action: () -> Void

    /// Orange beside the result it is about; a link under a grid of the record, so one orange button is enough.
    enum Rank {
        case primary
        case secondary
        case link
    }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    private var style: BelloButtonStyle {
        switch rank {
        case .primary: .belloPrimary
        case .secondary: .belloSecondary
        case .link: .belloLink
        }
    }

    var body: some View {
        Button(action: action) {
            // No symbol at the accessibility sizes: its room is what a long word ("perkembangan") needs to stay whole.
            if dynamicTypeSize.isAccessibilitySize {
                Text(title)
            } else {
                Label { Text(title) } icon: { Image(icon: .photoStack) }
            }
        }
        .buttonStyle(style)
        .accessibilityLabel(
            Text(verbatim: SpokenLabel.join([title.resolved(in: locale)] + context, locale: locale))
        )
        .accessibilityInputLabels([Text(title)])
        .accessibilityIdentifier(identifier)
    }
}
