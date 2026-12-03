//
//  VisitCoverPhotos.swift
//  BelloHub
//

import SwiftUI

/// The visit's before and after side by side, filling its cover (D163, V1): the thumbnails at once, then the whole
/// pictures, decrypted only while the cover is on screen. VoiceOver reads them on the grid below.
struct VisitCoverPhotos: View {
    let pair: BeforeAfterPair
    let loadThumbnail: (Photo) async -> Data?
    let loadFull: (Photo) async -> PhotoData?

    private static let gap: CGFloat = 2

    var body: some View {
        HStack(spacing: Self.gap) {
            half(pair.before)
            half(pair.after)
        }
        .background(CoverPalette.shade)
        .accessibilityHidden(true)
    }

    private func half(_ photo: Photo) -> some View {
        Color.clear
            .overlay { VisitCoverPhoto(photo: photo, loadThumbnail: loadThumbnail, loadFull: loadFull) }
            .clipped()
    }
}
