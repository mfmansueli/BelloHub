//
//  AvatarReading.swift
//  BelloHubUITests
//

import XCTest

/// What two screenshots of one avatar circle say, the first with the initials and the second with the photo: how much
/// changed just outside the circle and in the corners of its square (a photo spilling past the edge), how much changed
/// inside (the photo showing), and whether a white inner ring is drawn (`Avatar` strokes it 1.5 pt wide, 1.5 pt in from
/// the edge): a thin band brighter than the photo or gradient on both sides of it, all around.
struct AvatarReading: CustomStringConvertible {
    /// Share of the points outside the circle whose color changed when the photo came.
    let changedOutside: Double
    /// Share of the points inside the circle whose color changed.
    let changedInside: Double
    /// Share of the angles where a bright band sits where the ring is drawn, with the initials and with the photo.
    let ringBefore: Double
    let ringAfter: Double

    init(before: ScreenPixels, after: ScreenPixels, circle: CGRect) {
        let center = CGPoint(x: circle.midX, y: circle.midY)
        let radius = min(circle.width, circle.height) / 2
        let angles = (0..<72).map { Double($0) * .pi / 36 }
        let point = { (distance: CGFloat, angle: Double) in
            CGPoint(x: center.x + distance * CGFloat(cos(angle)), y: center.y + distance * CGFloat(sin(angle)))
        }
        let corners = [(1, 1), (-1, 1), (1, -1), (-1, -1)].map { signX, signY in
            CGPoint(x: center.x + CGFloat(signX) * (radius - 4), y: center.y + CGFloat(signY) * (radius - 4))
        }
        let outside = [CGFloat(3), 6, 10].flatMap { offset in angles.map { point(radius + offset, $0) } } + corners
        let inside = [CGFloat(0.2), 0.4, 0.6].flatMap { share in angles.map { point(radius * share, $0) } }
        changedOutside = Self.changedShare(outside, before, after)
        changedInside = Self.changedShare(inside, before, after)
        let bands = angles.map { angle in
            Band(edge: point(radius - 0.6, angle), middle: point(radius - 2.25, angle), inner: point(radius - 5, angle))
        }
        ringBefore = Self.ringShare(bands, in: before)
        ringAfter = Self.ringShare(bands, in: after)
    }

    /// Three points on one radius: just inside the edge, the middle of the ring, and further in.
    private struct Band {
        let edge: CGPoint
        let middle: CGPoint
        let inner: CGPoint
    }

    var description: String {
        "changed outside \(percent(changedOutside)), inside \(percent(changedInside)); "
            + "inner ring with initials \(percent(ringBefore)), with the photo \(percent(ringAfter))"
    }

    private func percent(_ share: Double) -> String { "\(Int((share * 100).rounded()))%" }

    private static func changedShare(_ points: [CGPoint], _ before: ScreenPixels, _ after: ScreenPixels) -> Double {
        let changes = points.compactMap { spot -> Bool? in
            guard let old = before.color(at: spot), let new = after.color(at: spot) else { return nil }
            return old.distance(to: new) > 40
        }
        return changes.isEmpty ? 0 : Double(changes.filter { $0 }.count) / Double(changes.count)
    }

    /// The ring band (`middle`) is near white and brighter than just outside it (`edge`) and further in (`inner`).
    private static func ringShare(_ bands: [Band], in pixels: ScreenPixels) -> Double {
        let rings = bands.compactMap { band -> Bool? in
            guard let edge = pixels.color(at: band.edge), let middle = pixels.color(at: band.middle),
                  let inner = pixels.color(at: band.inner) else { return nil }
            return min(middle.red, middle.green, middle.blue) > 200
                && middle.luminance > edge.luminance + 8 && middle.luminance > inner.luminance + 8
        }
        return rings.isEmpty ? 0 : Double(rings.filter { $0 }.count) / Double(rings.count)
    }
}
