//
//  DataImage.swift
//  BelloHub
//

import SwiftUI
import UIKit

/// A photo from bytes in memory, filling its frame. A decoding failure shows a plain placeholder instead of nothing.
struct DataImage: View {
    let data: Data
    /// `.fill` crops to the frame (tiles); `.fit` shows the whole image (the photo viewer).
    var contentMode: ContentMode = .fill

    var body: some View {
        if let image = UIImage(data: data) {
            Image(uiImage: image).resizable().aspectRatio(contentMode: contentMode)
        } else {
            Palette.sunken
        }
    }
}
