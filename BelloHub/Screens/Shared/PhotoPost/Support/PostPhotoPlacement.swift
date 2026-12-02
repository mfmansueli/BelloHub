//
//  PostPhotoPlacement.swift
//  BelloHub
//

import CoreGraphics

/// How a photo fills its box (the whole box, the middle of the photo, as a tile does) and back: where on the photo a
/// point of the post is, for the brush. Pure.
struct PostPhotoPlacement: Equatable {
    /// The whole photo as it would be drawn, past the box's edges.
    let drawn: CGRect

    init(photo: CGSize, filling box: CGRect) {
        let scale = max(box.width / photo.width, box.height / photo.height)
        let size = CGSize(width: photo.width * scale, height: photo.height * scale)
        drawn = CGRect(
            x: box.midX - size.width / 2, y: box.midY - size.height / 2, width: size.width, height: size.height
        )
    }

    /// Post pixels to photo units (`TurnedBox`).
    func photoPoint(_ point: CGPoint) -> CGPoint {
        CGPoint(x: (point.x - drawn.minX) / drawn.width, y: (point.y - drawn.minY) / drawn.width)
    }

    func postPoint(_ point: CGPoint) -> CGPoint {
        CGPoint(x: drawn.minX + point.x * drawn.width, y: drawn.minY + point.y * drawn.width)
    }

    /// A width in post pixels, in photo units.
    func photoLength(_ length: CGFloat) -> CGFloat { length / drawn.width }
}
