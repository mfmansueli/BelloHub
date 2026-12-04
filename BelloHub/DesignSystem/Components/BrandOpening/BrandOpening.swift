//
//  BrandOpening.swift
//  BelloHub
//

import SwiftUI

/// The animated icon with its name, at one moment of `BrandOpeningTimeline` (D165). Decorative: the caller hides it
/// from VoiceOver. The melting is the system's own (`alphaThreshold` over `blur`), so no shape is morphed by hand.
struct BrandOpening: View {
    let time: TimeInterval

    @Environment(\.colorScheme) private var colorScheme

    /// The icon's own canvas.
    private static let side: CGFloat = 1024
    private static let letterSize: CGFloat = 294
    private static let gapUnderIcon: CGFloat = 96
    /// The still icon's size, the same from the first frame to the last (owner 2026-12-04: it used to start bigger
    /// and shrink 24 % as the name came, so the icon seemed to jump).
    private static let iconShare: CGFloat = 0.4256

    var body: some View {
        Canvas { context, size in
            draw(BrandOpeningTimeline(time: time), in: &context, size: size)
        }
        .accessibilityIgnoresInvertColors()
    }

    private var isDark: Bool { colorScheme == .dark }
    /// The letter alone on the page, before the orange is behind it.
    private var bareLetter: Color { isDark ? BrandPalette.letter : BrandPalette.tile }
    private var nameInk: Color { isDark ? BrandPalette.letter : Palette.ink }

    private static var nameHeight: CGFloat {
        letterSize * (2 * BrandNameWord.height + BrandNameWord.gap)
    }

    private func draw(_ moment: BrandOpeningTimeline, in context: inout GraphicsContext, size: CGSize) {
        let scale = min(size.width, size.height) * Self.iconShare / Self.side
        // The icon goes up and the name is born under it: the two together stay centred.
        let rise = (Self.nameHeight + Self.gapUnderIcon) / 2 * scale * moment.lift
        context.translateBy(x: size.width / 2, y: size.height / 2 - rise)
        var name = context
        name.scaleBy(x: scale, y: scale)
        drawName(moment, in: &name)
        context.scaleBy(x: scale, y: scale)
        context.translateBy(x: -Self.side / 2, y: -Self.side / 2)
        drawTile(moment, in: &context)
        drawRelief(moment, in: &context)
        drawLetter(moment, in: &context)
    }

    // MARK: - Icon

    private static let square = CGRect(x: 0, y: 0, width: side, height: side)
    private static let outline = Path(
        roundedRect: square, cornerRadius: side * BrandIconGeometry.cornerRatio, style: .continuous
    )

    /// The orange opens from inside the bowl and fills the icon's outline.
    private func drawTile(_ moment: BrandOpeningTimeline, in context: inout GraphicsContext) {
        guard moment.orange > 0 else { return }
        guard moment.orange < 1 else { return context.fill(Self.outline, with: .color(BrandPalette.tile)) }
        context.drawLayer { layer in
            layer.clip(to: Self.outline)
            let reach = CGSize(width: 940 * moment.orange, height: 1010 * moment.orange)
            let opening = CGRect(
                x: 560 - reach.width, y: 640 - reach.height, width: reach.width * 2, height: reach.height * 2
            )
            layer.fill(Path(ellipseIn: opening), with: .color(BrandPalette.tile))
        }
    }

    /// The green comes out from behind the letter, never inside the bowl.
    private func drawRelief(_ moment: BrandOpeningTimeline, in context: inout GraphicsContext) {
        guard moment.reliefTime > 0 else { return }
        let relief = context.resolve(Image("BrandMarkRelief"))
        guard moment.reliefTime < 1 else { return context.draw(relief, in: Self.square) }
        context.drawLayer { layer in
            layer.opacity = min(moment.reliefTime * 4, 1)
            layer.clipToLayer { $0.draw(relief, in: Self.square) }
            layer.translateBy(x: 470, y: 500)
            layer.scaleBy(x: 0.78 + 0.22 * moment.relief, y: 0.94 + 0.06 * moment.relief)
            layer.translateBy(x: -470, y: -500)
            layer.draw(relief, in: Self.square)
        }
    }

    private func drawLetter(_ moment: BrandOpeningTimeline, in context: inout GraphicsContext) {
        let front = context.resolve(Image("BrandMarkFront"))
        guard !moment.isLetterWhole else {
            context.draw(front, in: Self.square)
            // On a light page the letter starts orange and turns ivory as the orange opens behind it.
            let tint = 1 - min(max((moment.orange - 0.12) / 0.38, 0), 1)
            guard !isDark, tint > 0 else { return }
            context.drawLayer { layer in
                layer.opacity = tint
                layer.clipToLayer { $0.draw(front, in: Self.square) }
                layer.fill(Path(Self.square), with: .color(BrandPalette.tile))
            }
            return
        }
        guard moment.born > 0 else { return }
        context.drawLayer { melted in
            melted.addFilter(.alphaThreshold(min: 0.5, color: bareLetter))
            melted.addFilter(.blur(radius: moment.softness * 0.58))
            melted.drawLayer { layer in
                if moment.letter < 1 {
                    var drop = layer
                    drop.opacity = 1 - moment.letter
                    drop.fill(dropPath(moment), with: .color(.white))
                }
                if moment.letter > 0 {
                    var exact = layer
                    exact.opacity = moment.letter
                    exact.draw(front, in: Self.square)
                }
            }
        }
    }

    /// The drop so far: the filled line behind the head, and the head.
    private func dropPath(_ moment: BrandOpeningTimeline) -> Path {
        let head = BrandDropLine.head(at: moment.run)
        let born = min(moment.born, 1)
        var path = Path()
        var previous: (center: CGPoint, radius: CGFloat)?
        for index in 0...head.index {
            let point = BrandDropLine.points[index]
            let center = point.center
            // The thin joint at the top of the bowl would melt away while the drop is soft.
            let radius = max(point.radius, 0.6 * moment.softness) * moment.fill(at: point.share) * born
            path.addEllipse(in: Self.circle(center, radius))
            if let previous { path.addPath(Self.bridge(previous, (center, radius))) }
            previous = (center, radius)
        }
        // Round when it is born, gone into the stem at the end.
        let run = moment.run
        let gone = 1 - BrandOpeningTimeline.soft(min(max((run - 0.9) / 0.1, 0), 1))
        let own = max(BrandDropLine.points[head.index].radius, 46) * 1.02
        let size = (74 + (own - 74) * min(max((run - 0.02) / 0.12, 0), 1)) * moment.born * (0.3 + 0.7 * gone)
        path.addEllipse(in: Self.circle(head.center, size))
        return path
    }

    private static func circle(_ center: CGPoint, _ radius: CGFloat) -> CGRect {
        CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
    }

    /// The skin between two circles of the line, so they read as one shape.
    private static func bridge(
        _ from: (center: CGPoint, radius: CGFloat), _ to: (center: CGPoint, radius: CGFloat)
    ) -> Path {
        let angle = atan2(to.center.y - from.center.y, to.center.x - from.center.x) + .pi / 2
        let side = CGPoint(x: cos(angle), y: sin(angle))
        var path = Path()
        path.move(to: CGPoint(x: from.center.x + side.x * from.radius, y: from.center.y + side.y * from.radius))
        path.addLine(to: CGPoint(x: to.center.x + side.x * to.radius, y: to.center.y + side.y * to.radius))
        path.addLine(to: CGPoint(x: to.center.x - side.x * to.radius, y: to.center.y - side.y * to.radius))
        path.addLine(to: CGPoint(x: from.center.x - side.x * from.radius, y: from.center.y - side.y * from.radius))
        path.closeSubpath()
        return path
    }

    // MARK: - Name

    /// Each word comes out from under what is above it as a round block and slims down into letters. The lower word is
    /// drawn first, so it passes behind.
    private func drawName(_ moment: BrandOpeningTimeline, in context: inout GraphicsContext) {
        for (index, word) in BrandNameWord.allCases.enumerated().reversed() {
            let state = moment.word(index)
            guard state.progress > 0 else { continue }
            let height = Self.letterSize * BrandNameWord.height
            let line = CGFloat(index) * (height + Self.letterSize * BrandNameWord.gap)
            var place = context
            place.translateBy(x: 0, y: Self.side / 2 + Self.gapUnderIcon + line + height / 2 - 210 * state.drop)
            place.scaleBy(x: state.scale, y: state.height)
            draw(word, state, height: height, in: &place)
        }
    }

    private func draw(
        _ word: BrandNameWord, _ state: BrandOpeningTimeline.Word, height: CGFloat, in context: inout GraphicsContext
    ) {
        let letters = context.resolve(word.image)
        let width = Self.letterSize * word.width
        let frame = CGRect(x: -width / 2, y: -height / 2, width: width, height: height)
        // Set inside a mask: a template image keeps the first shading it is resolved with.
        guard state.letters < 1 else {
            return context.drawLayer { layer in
                layer.clipToLayer { $0.draw(letters, in: frame) }
                layer.fill(Path(frame), with: .color(nameInk))
            }
        }
        let soft = 1 - state.letters
        context.drawLayer { melted in
            // A low threshold over the blur makes the letters fat, as the block is; the block fades into them, so the
            // holes of the letters open from their middle.
            melted.addFilter(.alphaThreshold(min: 0.5 - 0.3 * soft, color: nameInk))
            melted.addFilter(.blur(radius: 26 * soft))
            melted.drawLayer { layer in
                if state.block > 0.01 {
                    var block = layer
                    block.opacity = state.block
                    let around = -34 * soft * soft
                    block.fill(
                        Path(roundedRect: frame.insetBy(dx: around, dy: around), cornerRadius: 84, style: .continuous),
                        with: .color(.white)
                    )
                }
                layer.draw(letters, in: frame)
            }
        }
    }
}

#Preview {
    TimelineView(.animation) { context in
        BrandOpening(time: context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 3))
    }
    .background(Palette.bg)
}
