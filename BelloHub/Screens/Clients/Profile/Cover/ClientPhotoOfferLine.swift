//
//  ClientPhotoOfferLine.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// "Use the new photo?" under a client's cover (D177): she sent a photo from the booking page while her record already
/// had one. The current photo stays until the professional chooses: Use puts the new one in its place, Keep current
/// deletes the new one. One quiet line with the new photo small beside it, so she sees what she is choosing; no
/// notice, no badge.
struct ClientPhotoOfferLine: View {
    let offer: ClientPhotoOffer
    let name: String
    let onUse: () -> Void
    let onDismiss: () -> Void

    @State private var picture: Image?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private static let side: CGFloat = 40

    var body: some View {
        HStack(alignment: .center, spacing: Spacing.sm) {
            Avatar(name: name, id: offer.clientID.uuidString, size: Self.side, photo: picture)
                .fixedAvatarText()
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("clientRecord.photoOffer.title")
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                buttons
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.xs)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.photoOffer")
        .task(id: offer.id) { picture = UIImage(data: offer.photo).map(Image.init(uiImage:)) }
    }

    /// Side by side while both fit; one under the other at the accessibility sizes or when a language makes them long.
    @ViewBuilder
    private var buttons: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 0) { use; dismiss }
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Spacing.md) { use; dismiss }
                VStack(alignment: .leading, spacing: 0) { use; dismiss }
            }
        }
    }

    private var use: some View {
        Button(action: onUse) { Text("clientRecord.photoOffer.use") }
            .buttonStyle(.belloLink)
            .accessibilityIdentifier("clientRecord.photoOffer.use")
    }

    private var dismiss: some View {
        Button(action: onDismiss) { Text("clientRecord.photoOffer.notNow") }
            .buttonStyle(.belloQuietLink)
            .accessibilityIdentifier("clientRecord.photoOffer.notNow")
    }
}

#if DEBUG
#Preview {
    ClientPhotoOfferLine(
        offer: ClientPhotoOffer(id: "preview", clientID: UUID(), photo: Data(), receivedAt: .now),
        name: "Ana Costa", onUse: {}, onDismiss: {}
    )
    .padding()
    .background(Palette.bg)
}
#endif
