//
//  DataImage.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// A photo from bytes in memory, filling its frame. A decoding failure shows a plain placeholder instead of nothing.
/// Smart Invert leaves it as it is: an inverted photo of skin or a treatment area is unreadable and alarming
/// (accessibility-parity.md item 11). Every client photo (thumbnails, the viewer, before and after) draws through here.
struct DataImage: View {
    let data: Data
    /// `.fill` crops to the frame (tiles); `.fit` shows the whole image (the photo viewer).
    var contentMode: ContentMode = .fill

    var body: some View {
        if let image = UIImage(data: data) {
            Image(uiImage: image).resizable().aspectRatio(contentMode: contentMode)
                .accessibilityIgnoresInvertColors()
        } else {
            Palette.sunken
        }
    }
}
