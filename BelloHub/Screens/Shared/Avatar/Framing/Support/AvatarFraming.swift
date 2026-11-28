//
//  AvatarFraming.swift
//  BelloHub
//

import SwiftUI

/// Where the photo sits under the circle of the Move and scale step (PHOTO-2), as a value with no IO, so every rule of
/// the step is tested here and the view only draws it.
///
/// Lengths are in circle diameters, so the rules do not depend on the screen: at `zoom` 1 the photo's shorter side
/// is exactly the circle's diameter, and `offset` is how far the photo's centre sits from the circle's centre. Every
/// change is clamped so the photo always covers the circle's whole square: the saved picture is that square, so it
/// never gets an empty corner.
struct AvatarFraming: Equatable {
    /// The photo's upright size in pixels: its proportions place it, its pixels set how far it can zoom.
    let pixelSize: CGSize
    /// 1 shows the photo's shorter side edge to edge in the circle; up to `maximumZoom`.
    private(set) var zoom: CGFloat = 1
    /// The photo's centre from the circle's centre, in diameters; positive is right and down.
    private(set) var offset: CGSize = .zero

    /// One pinch, drag or both at once, in diameters: the photo zooms around `anchor` (from the circle's centre),
    /// then follows the fingers by `translation`.
    struct Adjustment: Equatable {
        var magnification: CGFloat = 1
        var anchor: CGPoint = .zero
        var translation: CGSize = .zero

        init(magnification: CGFloat = 1, anchor: CGPoint = .zero, translation: CGSize = .zero) {
            self.magnification = magnification
            self.anchor = anchor
            self.translation = translation
        }

        /// A gesture's values in screen points (nil for the half of a pinch-and-drag that has not started), turned
        /// into diameters of `circle`.
        init(magnification: CGFloat?, pinchStart: CGPoint?, translation: CGSize?, circle: CGRect) {
            let diameter = max(1, circle.width)
            self.magnification = magnification ?? 1
            self.anchor = pinchStart.map { AvatarFraming.anchor(of: $0, in: circle) } ?? .zero
            self.translation = translation.map {
                CGSize(width: $0.width / diameter, height: $0.height / diameter)
            } ?? .zero
        }
    }

    /// The four ways VoiceOver moves the photo (the photo itself goes that way, as a finger would drag it).
    enum Direction: CaseIterable {
        case up, down, left, right
    }

    /// The saved square is never zoomed into below this many source pixels: the record's 100 pt circle needs 300 px
    /// at 3x, and a smaller square would look soft full screen.
    static let smallestSavedSide: CGFloat = 512
    /// Where a double tap zooms to (or the deepest zoom, when the photo allows less).
    static let doubleTapZoom: CGFloat = 2.5
    /// One VoiceOver swipe up or down.
    static let zoomStep: CGFloat = 1.25
    /// One VoiceOver move, in diameters.
    static let moveStep: CGFloat = 0.1

    init(pixelSize: CGSize) {
        self.pixelSize = CGSize(width: max(1, pixelSize.width), height: max(1, pixelSize.height))
    }

    /// The photo framed as `crop` (a `cropRect` saved earlier) frames it, so Adjust framing opens where she left it;
    /// centred at zoom 1 without one. A crop this photo cannot show exactly (deeper than `maximumZoom`) comes as close
    /// as the rules allow.
    init(pixelSize: CGSize, crop: CGRect?) {
        self.init(pixelSize: pixelSize)
        guard let crop, crop.width > 0, crop.height > 0 else { return }
        zoom = min(max(shorterSide / (crop.width * self.pixelSize.width), 1), maximumZoom)
        let photo = size
        offset = CGSize(width: photo.width * (0.5 - crop.midX), height: photo.height * (0.5 - crop.midY))
        self = clamped()
    }

    // MARK: - Reading

    /// How far this photo can zoom: until the framed square would be `smallestSavedSide` pixels of the original as it
    /// is kept (`AvatarPhotoOriginal.longestSide`), so the framing she chooses can always be shown again by Adjust
    /// framing; 1 (no zoom) when the photo is already that small. At most 4x (a square photo kept at 2048 px).
    var maximumZoom: CGFloat {
        let kept = min(1, CGFloat(AvatarPhotoOriginal.longestSide) / max(pixelSize.width, pixelSize.height))
        return max(1, shorterSide * kept / Self.smallestSavedSide)
    }

    /// The photo's size on screen, in diameters.
    var size: CGSize {
        CGSize(width: pixelSize.width / shorterSide * zoom, height: pixelSize.height / shorterSide * zoom)
    }

    var isZoomed: Bool {
        zoom > 1 + Self.tolerance
    }

    var canZoomIn: Bool {
        zoom < maximumZoom - Self.tolerance
    }

    /// The framed square as fractions of the photo's width and height (0 to 1), top-left origin.
    var cropRect: CGRect {
        let photo = size
        let originX = (photo.width / 2 - offset.width - 0.5) / photo.width
        let originY = (photo.height / 2 - offset.height - 0.5) / photo.height
        let rect = CGRect(x: originX, y: originY, width: 1 / photo.width, height: 1 / photo.height)
        return rect.intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
    }

    /// Whether `direction` would move the photo at all (it stops where the circle meets its edge).
    func canMove(_ direction: Direction) -> Bool {
        let next = moved(direction)
        return abs(next.offset.width - offset.width) > Self.tolerance
            || abs(next.offset.height - offset.height) > Self.tolerance
    }

    // MARK: - Changing

    /// The photo zoomed to `factor` times its zoom now, around `anchor`, the point that stays under the fingers.
    func zoomed(by factor: CGFloat, around anchor: CGPoint = .zero) -> AvatarFraming {
        zoomed(to: zoom * factor, around: anchor)
    }

    func zoomed(to target: CGFloat, around anchor: CGPoint = .zero) -> AvatarFraming {
        var next = self
        next.zoom = min(max(target, 1), maximumZoom)
        let ratio = next.zoom / zoom
        next.offset = CGSize(
            width: anchor.x + (offset.width - anchor.x) * ratio,
            height: anchor.y + (offset.height - anchor.y) * ratio
        )
        return next.clamped()
    }

    func moved(by translation: CGSize) -> AvatarFraming {
        var next = self
        next.offset = CGSize(width: offset.width + translation.width, height: offset.height + translation.height)
        return next.clamped()
    }

    func moved(_ direction: Direction) -> AvatarFraming {
        switch direction {
        case .up: moved(by: CGSize(width: 0, height: -Self.moveStep))
        case .down: moved(by: CGSize(width: 0, height: Self.moveStep))
        case .left: moved(by: CGSize(width: -Self.moveStep, height: 0))
        case .right: moved(by: CGSize(width: Self.moveStep, height: 0))
        }
    }

    /// A pinch and a drag together: zoom around the pinch's first point, then follow the fingers.
    func adjusted(by adjustment: Adjustment) -> AvatarFraming {
        zoomed(by: adjustment.magnification, around: adjustment.anchor).moved(by: adjustment.translation)
    }

    /// A double tap: back to the whole circle when zoomed in, else in towards the tapped point.
    func toggledZoom(around anchor: CGPoint) -> AvatarFraming {
        isZoomed ? zoomed(to: 1) : zoomed(to: Self.doubleTapZoom, around: anchor)
    }

    /// One VoiceOver swipe up (`in`) or down.
    func stepped(in zoomsIn: Bool) -> AvatarFraming {
        zoomed(by: zoomsIn ? Self.zoomStep : 1 / Self.zoomStep)
    }

    // MARK: - Pixels

    /// Whether two `cropRect`s frame the same square: reframing she did not change saves nothing.
    static func isSameCrop(_ lhs: CGRect, _ rhs: CGRect) -> Bool {
        abs(lhs.minX - rhs.minX) < tolerance && abs(lhs.minY - rhs.minY) < tolerance
            && abs(lhs.width - rhs.width) < tolerance && abs(lhs.height - rhs.height) < tolerance
    }

    /// `rect` (a `cropRect`) in the pixels of an upright image of `pixelSize`: whole pixels, square, inside the image.
    static func pixelRect(for rect: CGRect, in pixelSize: CGSize) -> CGRect {
        let width = max(1, pixelSize.width.rounded(.down))
        let height = max(1, pixelSize.height.rounded(.down))
        let side = max(1, min((rect.width * width).rounded(), (rect.height * height).rounded(), width, height))
        let originX = min(max(0, (rect.minX * width).rounded()), width - side)
        let originY = min(max(0, (rect.minY * height).rounded()), height - side)
        return CGRect(x: originX, y: originY, width: side, height: side)
    }

    // MARK: - Screen points

    /// The circle on a screen of `size` whose safe area is `safeArea`: as large as the safe area allows, `margin` from
    /// its edges, in its centre (the photo and the dimming still reach under the bars).
    static func circle(in size: CGSize, safeArea: EdgeInsets, margin: CGFloat) -> CGRect {
        let width = max(0, size.width - safeArea.leading - safeArea.trailing)
        let height = max(0, size.height - safeArea.top - safeArea.bottom)
        let diameter = max(1, min(width, height) - 2 * margin)
        return CGRect(
            x: safeArea.leading + (width - diameter) / 2, y: safeArea.top + (height - diameter) / 2,
            width: diameter, height: diameter
        )
    }

    /// A point on screen as seen from the circle's centre, in diameters (where a pinch or a double tap zooms around).
    static func anchor(of point: CGPoint, in circle: CGRect) -> CGPoint {
        let diameter = max(1, circle.width)
        return CGPoint(x: (point.x - circle.midX) / diameter, y: (point.y - circle.midY) / diameter)
    }

    // MARK: - Private

    /// Below a thousandth of a diameter nothing visible changes; it absorbs floating-point noise.
    private static let tolerance: CGFloat = 0.001

    private var shorterSide: CGFloat {
        min(pixelSize.width, pixelSize.height)
    }

    /// The offset pulled back until the photo covers the circle's square: half of what the photo is larger than the
    /// circle, each way.
    private func clamped() -> AvatarFraming {
        var next = self
        let photo = size
        let limitX = max(0, (photo.width - 1) / 2)
        let limitY = max(0, (photo.height - 1) / 2)
        next.offset = CGSize(
            width: min(max(offset.width, -limitX), limitX), height: min(max(offset.height, -limitY), limitY)
        )
        return next
    }
}
