//
//  FaceRegionMapping.swift
//  BelloHub
//

import CoreGraphics

/// Turns what Vision reports (from the bottom left corner) into what the post hides (photo units, from the top left).
/// The shapes are generous on purpose: half an eye left visible would give the person away. Pure.
enum FaceRegionMapping {
    /// The band, in distances between the two eyes: past both outer corners, and tall enough for the brows.
    static let bandLength: CGFloat = 2.3
    static let bandHeight: CGFloat = 0.8
    /// The oval, in sizes of Vision's box, which stops at the brows and leaves out the forehead and the ears.
    static let faceWidth: CGFloat = 1.3
    static let faceHeight: CGFloat = 1.55
    /// How far the oval moves up from the box's middle, in box heights, to take the forehead in.
    static let faceLift: CGFloat = 0.12

    /// `box` is normalized; the eye points are in pixels. Without both eyes (a profile) the band is placed where the
    /// eyes of a face are.
    static func region(box: CGRect, leftEye: [CGPoint], rightEye: [CGPoint], imageSize: CGSize) -> FaceRegion {
        let aspect = imageSize.height / imageSize.width
        let face = CGRect(
            x: box.minX, y: (1 - box.maxY) * aspect, width: box.width, height: box.height * aspect
        )
        guard let left = center(of: leftEye, imageSize: imageSize),
              let right = center(of: rightEye, imageSize: imageSize), left != right else {
            return upright(face)
        }
        // From the eye at the left of the picture to the one at its right, so an upright face has no angle.
        let (first, second) = left.x <= right.x ? (left, right) : (right, left)
        let distance = hypot(second.x - first.x, second.y - first.y)
        let angle = atan2(second.y - first.y, second.x - first.x)
        let eyes = TurnedBox(
            center: CGPoint(x: (first.x + second.x) / 2, y: (first.y + second.y) / 2),
            size: CGSize(width: distance * bandLength, height: distance * bandHeight), angle: angle
        )
        return FaceRegion(face: oval(face, angle: angle), eyes: eyes)
    }

    // MARK: - Private

    private static func upright(_ face: CGRect) -> FaceRegion {
        let band = TurnedBox(
            center: CGPoint(x: face.midX, y: face.minY + face.height * 0.3),
            size: CGSize(width: face.width * 1.1, height: face.height * 0.4), angle: 0
        )
        return FaceRegion(face: oval(face, angle: 0), eyes: band)
    }

    private static func oval(_ face: CGRect, angle: CGFloat) -> TurnedBox {
        let lift = face.height * faceLift
        return TurnedBox(
            center: CGPoint(x: face.midX + sin(angle) * lift, y: face.midY - cos(angle) * lift),
            size: CGSize(width: face.width * faceWidth, height: face.height * faceHeight), angle: angle
        )
    }

    private static func center(of points: [CGPoint], imageSize: CGSize) -> CGPoint? {
        guard !points.isEmpty else { return nil }
        let count = CGFloat(points.count)
        let across = points.reduce(0) { $0 + $1.x } / count
        let upward = points.reduce(0) { $0 + $1.y } / count
        return CGPoint(x: across / imageSize.width, y: (imageSize.height - upward) / imageSize.width)
    }
}
