//
//  VisitCoverPhoto.swift
//  BelloHub
//

import SwiftUI

/// One photo of a visit's cover.
struct VisitCoverPhoto: View {
    let photo: Photo
    let loadThumbnail: (Photo) async -> Data?
    let loadFull: (Photo) async -> PhotoData?

    @State private var data: Data?

    var body: some View {
        ZStack {
            CoverPalette.shade
            if let data {
                DataImage(data: data)
            } else {
                Image(icon: .image).iconFont(28).foregroundStyle(PhotoOverlayPalette.ink)
            }
        }
        .task(id: photo.id) {
            data = await loadThumbnail(photo)
            if let full = await loadFull(photo) { data = full.image }
        }
    }
}
