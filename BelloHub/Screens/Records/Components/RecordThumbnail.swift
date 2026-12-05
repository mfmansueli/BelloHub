//
//  RecordThumbnail.swift
//  BelloHub
//

import SwiftUI

/// A photo's thumbnail, decrypted on demand through `load` (thumbnail only, never the full image). It shows a quiet
/// placeholder while loading, and a warning sign when the bytes cannot be read, so a damaged photo says so and never
/// breaks a card.
struct RecordThumbnail: View {
    let photo: Photo
    /// The side of the square, or nil to fill whatever frame the parent gives (a grid cell).
    var size: CGFloat? = 56
    let load: (Photo) async -> Data?

    @State private var data: Data?
    @State private var didFail = false

    var body: some View {
        Group {
            if let data {
                DataImage(data: data)
            } else {
                ZStack {
                    Palette.sunken
                    if didFail { failed } else { waiting }
                }
            }
        }
        .frame(width: size, height: size)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
        .task(id: photo.id) {
            data = await load(photo)
            didFail = data == nil
        }
        .accessibilityHidden(true)
    }

    private var waiting: some View {
        Image(icon: .image).iconFont((size ?? 60) / 3).foregroundStyle(Palette.ink2)
    }

    /// With its words where they fit: a small square has only the sign.
    private var failed: some View {
        ViewThatFits {
            VStack(spacing: Spacing.xs) {
                failureSign
                Text("clientRecord.photos.didNotOpen").font(Typography.footnote).fixedSize()
            }
            .padding(Spacing.xs)
            failureSign
        }
        .foregroundStyle(Palette.coralText)
    }

    private var failureSign: some View {
        Image(icon: .alert).iconFont((size ?? 60) / 3)
    }
}
