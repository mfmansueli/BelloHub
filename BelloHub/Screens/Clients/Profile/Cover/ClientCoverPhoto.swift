//
//  ClientCoverPhoto.swift
//  BelloHub
//

import SwiftUI

/// Her photo filling the record's cover: the small image at once, then the whole one, decrypted only while the cover
/// is on screen. When it cannot be read her initials stand in, so the cover is never blank.
struct ClientCoverPhoto: View {
    let name: String
    let ownerID: UUID

    @State private var full: Image?
    @State private var didFail = false
    @Environment(AvatarPhotoService.self) private var photos: AvatarPhotoService?
    @Environment(\.locale) private var locale

    /// The longest side the stored square has.
    private static let pixelSide: CGFloat = 1024

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                let pair = AvatarPalette.pair(for: ownerID.uuidString)
                LinearGradient(colors: [pair.start, pair.end], startPoint: .topLeading, endPoint: .bottomTrailing)
                if let image = full ?? photos?.thumbnail(for: ownerID) {
                    image.resizable().scaledToFill()
                        .accessibilityIgnoresInvertColors()
                } else if didFail {
                    Text(verbatim: Initials.make(from: name, locale: locale))
                        .font(Typography.monogram)
                        .dynamicTypeSize(.large)
                        .foregroundStyle(pair.text)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .accessibilityHidden(true)
        .task(id: photos?.version(of: ownerID)) { await load() }
    }

    private func load() async {
        full = nil
        didFail = false
        await photos?.loadThumbnail(for: ownerID)
        full = await photos?.image(for: ownerID, maxPixelSide: Self.pixelSide)
        didFail = full == nil
    }
}
