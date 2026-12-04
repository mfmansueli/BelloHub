//
//  SnapshotRenderer.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import UIKit

/// Draws a component once with `ImageRenderer`, in one `SnapshotConfiguration`, at its host's width, and reads
/// back what it drew: every text's final layout (`Text.LayoutKey`, which SwiftUI publishes for any reader) with its
/// place, and the component's own size before the width clamps it. No window, no simulator screen: a drawing takes a
/// few milliseconds.
@MainActor
enum SnapshotRenderer {
    /// What one drawing gave.
    struct Capture {
        let texts: [SnapshotText]
        /// The size the component took for itself, which a fixed-size row can make wider than the width.
        let contentSize: CGSize
        /// The width the component was given: the screen's minus the host's gutters.
        let width: CGFloat
        let image: CGImage?
        /// The component's top leading corner in the image, in points.
        let origin: CGPoint
        let scale: CGFloat
    }

    /// Room above and below the component in an image, so a shadow or a tab that stands out shows.
    static let margin = Spacing.md

    /// Lays `content` out as a host with `inset` gutters on each side would, and with `drawsImage` draws it too.
    /// The checks need the layout only: SwiftUI publishes the texts' layouts before anything is drawn, and drawing
    /// (glass above all) is most of a capture's cost, so an image is made only for a finding, a hidden copy or a
    /// sheet. `hidesText` draws every text empty, for `invisibleTexts`.
    static func capture(
        _ content: AnyView, in configuration: SnapshotConfiguration, inset: CGFloat, drawsImage: Bool = false,
        scale: CGFloat = 1, hidesText: Bool = false
    ) -> Capture {
        let recorder = Recorder()
        let width = configuration.screenWidth - 2 * inset
        let root = Group {
            if hidesText { content.textRenderer(BlankTextRenderer()) } else { content }
        }
        .background { GeometryReader { SizeSink(size: $0.size, recorder: recorder) } }
        .frame(width: width)
        .fixedSize(horizontal: false, vertical: true)
        .overlayPreferenceValue(Text.LayoutKey.self) { layouts in
            GeometryReader { LayoutSink(layouts: layouts, proxy: $0, recorder: recorder) }
        }
        .padding(.horizontal, inset)
        .padding(.vertical, margin)
        .background(Palette.bg)
        .environment(\.locale, configuration.locale)
        .environment(\.layoutDirection, configuration.layoutDirection)
        .environment(\.dynamicTypeSize, configuration.typeSize)
        .environment(\.colorScheme, configuration.colorScheme)
        .environment(\._colorSchemeContrast, configuration.contrast)
        // Still frames: the hero's mist and every entrance hold their resting state.
        .environment(\.isMotionDisabled, true)
        .environment(\.isStaticRendering, true)
        let renderer = ImageRenderer(content: root)
        renderer.scale = scale
        renderer.proposedSize = ProposedViewSize(width: configuration.screenWidth, height: nil)
        let image: CGImage?
        if drawsImage {
            image = renderer.cgImage
        } else {
            // The renderer lays the view out and hands back its size and a drawing closure, which is never called.
            renderer.render { _, _ in }
            image = nil
        }
        return Capture(
            texts: recorder.texts(), contentSize: recorder.contentSize, width: width, image: image,
            origin: CGPoint(x: inset, y: margin), scale: scale
        )
    }

    /// The texts of `drawn` that left no pixel of their own: hidden (`.hidden()`, opacity 0) copies such as the
    /// measured words of `SegmentFitLayout`, which publish a layout like any text. `bare` is the same drawing with
    /// every text empty. A text is looked at only where no other text's lines are (a hidden copy under a shown word
    /// would otherwise borrow its pixels); one with no such place left counts as shown, so a text buried under
    /// another is still reported. Rounds repeat, since setting a hidden copy aside frees the place of the next.
    static func invisibleTexts(in drawn: Capture, bare: Capture) -> Set<Int> {
        guard let drawnImage = drawn.image, let bareImage = bare.image,
              drawnImage.width == bareImage.width, drawnImage.height == bareImage.height,
              let drawnPixels = pixels(drawnImage), let barePixels = pixels(bareImage) else { return [] }
        let compare = PixelComparison(
            drawn: drawnPixels, bare: barePixels, width: drawnImage.width, height: drawnImage.height,
            origin: drawn.origin, scale: drawn.scale
        )
        let texts = drawn.texts.filter { !$0.frame.isNull }
        var invisible: Set<Int> = []
        var changed = true
        while changed {
            changed = false
            for text in texts where !invisible.contains(text.index) {
                let others = texts.filter { $0.index != text.index && !invisible.contains($0.index) }.flatMap(\.lines)
                if compare.drewNothing(in: text.lines, apartFrom: others) {
                    invisible.insert(text.index)
                    changed = true
                }
            }
        }
        return invisible
    }

    // MARK: - Pixels

    private static func pixels(_ image: CGImage) -> [UInt8]? {
        let width = image.width, height = image.height
        var data = [UInt8](repeating: 0, count: width * height * 4)
        let drew = data.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return drew ? data : nil
    }

    /// Two drawings of the same component, pixel by pixel (RGBA, rows from the top).
    private struct PixelComparison {
        let drawn: [UInt8]
        let bare: [UInt8]
        let width: Int
        let height: Int
        let origin: CGPoint
        let scale: CGFloat

        /// Whether the pixels of `lines` outside `others` are the same in both drawings, by more than a rounding
        /// step. False when no such pixel is left: a text with no place of its own counts as drawn.
        func drewNothing(in lines: [CGRect], apartFrom others: [CGRect]) -> Bool {
            let boxes = lines.map(pixelBox)
            let covers = others.map(pixelBox)
            var looked = false
            for box in boxes where !box.isNull && !box.isEmpty {
                for row in Int(box.minY)..<Int(box.maxY) {
                    for column in Int(box.minX)..<Int(box.maxX) {
                        let point = CGPoint(x: CGFloat(column) + 0.5, y: CGFloat(row) + 0.5)
                        if covers.contains(where: { $0.contains(point) }) { continue }
                        looked = true
                        if differs(at: row * width + column) { return false }
                    }
                }
            }
            return looked
        }

        private func pixelBox(_ rect: CGRect) -> CGRect {
            rect.offsetBy(dx: origin.x, dy: origin.y)
                .applying(CGAffineTransform(scaleX: scale, y: scale))
                .integral
                .intersection(CGRect(x: 0, y: 0, width: width, height: height))
        }

        private func differs(at pixel: Int) -> Bool {
            let start = pixel * 4
            return (start..<(start + 4)).contains { abs(Int(drawn[$0]) - Int(bare[$0])) > 8 }
        }
    }

    // MARK: - Recording

    /// Collects what the probes saw while the renderer drew. The last layout pass wins.
    @MainActor
    private final class Recorder {
        var layouts: [(origin: CGPoint, layout: Text.Layout)] = []
        var contentSize: CGSize = .zero

        func texts() -> [SnapshotText] {
            layouts.enumerated().map { index, entry in
                let lines = entry.layout.map { line in
                    SnapshotText.wordsBox(
                        line: line.typographicBounds.rect, runs: line.map(\.typographicBounds.rect)
                    )
                    .offsetBy(dx: entry.origin.x, dy: entry.origin.y)
                }
                let read = SnapshotTextReader.lines(of: entry.layout)
                return SnapshotText(
                    index: index, string: read.map(SnapshotTextReader.string(of:)), lines: lines,
                    isTruncated: entry.layout.isTruncated,
                    brokenWords: read.map(SnapshotTextReader.brokenWords(in:)) ?? []
                )
            }
        }
    }

    /// Records the texts' layouts and places. A body with a `return` is plain code, not a view builder, so it can
    /// record before it answers.
    private struct LayoutSink: View {
        let layouts: [Text.LayoutKey.AnchoredLayout]
        let proxy: GeometryProxy
        let recorder: Recorder

        var body: some View {
            recorder.layouts = layouts.map { (proxy[$0.origin], $0.layout) }
            return Color.clear
        }
    }

    private struct SizeSink: View {
        let size: CGSize
        let recorder: Recorder

        var body: some View {
            recorder.contentSize = size
            return Color.clear
        }
    }

    /// Lays every text out as usual and draws none of it.
    private struct BlankTextRenderer: TextRenderer {
        func draw(layout: Text.Layout, in context: inout GraphicsContext) {}
    }
}
