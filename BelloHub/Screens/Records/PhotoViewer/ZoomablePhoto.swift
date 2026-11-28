//
//  ZoomablePhoto.swift
//  BelloHub
//

import SwiftUI

/// One page of the photo viewer: the record photo in `ZoomableContainer` (pinch, drag, double tap). Leaving the page
/// resets the zoom.
struct ZoomablePhoto: View {
    let photo: Photo
    let label: Text
    let load: (Photo) async -> PhotoData?

    var body: some View {
        ZoomableContainer(label: label, identifier: "photoViewer.photo.\(photo.id.uuidString)") {
            RecordPhotoImage(photo: photo, useThumbnail: false, fit: true, load: load)
        }
    }
}
