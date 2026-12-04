//
//  ClientAnswerHeader.swift
//  BelloHub
//

import SwiftUI

/// The top of a page that shows one answer from a client: her photo and her name in the serif title, and under it one
/// line that says which form it is and when. Shared by the review of her own forms (`FormReviewHeader`) and the health
/// form answer page, so both pages start the same way. At the accessibility sizes the photo goes above the words.
struct ClientAnswerHeader: View {
    let clientID: UUID
    let clientName: String
    /// "Skin follow-up · today, 15:51", already in the reader's language.
    let line: String
    let identifier: String

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    private static let avatarSize: CGFloat = 56

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Spacing.sm) { parts }
            } else {
                HStack(spacing: Spacing.row) { parts }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }

    @ViewBuilder
    private var parts: some View {
        PhotoAvatar(name: clientName, ownerID: clientID, size: Self.avatarSize)
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: clientName)
                .font(Typography.title)
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Text(spoken: line, locale: locale)
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

#if DEBUG
#Preview {
    ClientAnswerHeader(
        clientID: UUID(), clientName: "Ana Costa", line: "Health form · yesterday, 18:20", identifier: "preview"
    )
    .padding()
    .background(MistBackdrop())
}
#endif
