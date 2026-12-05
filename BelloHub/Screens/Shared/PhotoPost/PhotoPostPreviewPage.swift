//
//  PhotoPostPreviewPage.swift
//  BelloHub
//

import SwiftUI

/// One picture of the post in the preview, and the brush over it.
struct PhotoPostPreviewPage: View {
    let page: PostPage
    let scale: CGFloat
    let isBrushOn: Bool
    @Binding var isDrawing: Bool
    let onStroke: (BrushStroke) -> Void

    @Environment(\.locale) private var locale
    @State private var stroke: BrushStroke?
    @State private var placement: PostPhotoPlacement?

    private var size: CGSize {
        CGSize(width: page.layout.size.width * scale, height: page.layout.size.height * scale)
    }

    var body: some View {
        PostCanvasView(page: page)
            .scaleEffect(scale, anchor: .topLeading)
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            // The canvas is laid out left to right whatever the language (`PostLayout` already mirrors), and so is
            // the corner it is scaled from.
            .environment(\.layoutDirection, .leftToRight)
            .overlay { liveStroke }
            .clipShape(RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                    .strokeBorder(Palette.hairline, lineWidth: 1)
            }
            .contentShape(Rectangle())
            .highPriorityGesture(draw, including: isBrushOn ? .all : .subviews)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("photoPost.preview"))
            .accessibilityValue(Text(verbatim: value))
            .accessibilityAddTraits(.isImage)
            // With VoiceOver on, a double tap and then a drag draws.
            .accessibilityDirectTouch(isBrushOn, options: .requiresActivation)
            .accessibilityIdentifier("photoPost.preview.\(page.number)")
    }

    /// "Side by side, Before, Aug 12, 2026, After, Sep 30, 2026, Studio Marina, @studiomarina".
    private var value: String {
        let words = [page.template.title.resolved(in: locale)]
            + page.pictures.filter { page.layout.slots.map(\.photo).contains(index(of: $0)) }
                .flatMap { [$0.label, $0.date].compactMap(\.self) }
            + page.signature
        return words.joined(separator: ", ")
    }

    private func index(of picture: PostPage.Picture) -> Int {
        page.pictures.firstIndex { $0.photoID == picture.photoID } ?? 0
    }

    // MARK: - Brush

    private var liveStroke: some View {
        Canvas { context, _ in
            guard let stroke, let placement else { return }
            var path = Path()
            for (index, point) in stroke.points.enumerated() {
                let place = placement.postPoint(point).applying(CGAffineTransform(scaleX: scale, y: scale))
                if index == 0 {
                    path.move(to: place)
                    path.addLine(to: place)
                } else {
                    path.addLine(to: place)
                }
            }
            context.stroke(
                path, with: .color(PostPalette.brush),
                style: StrokeStyle(lineWidth: PostMetrics.brush * scale, lineCap: .round, lineJoin: .round)
            )
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// From the first touch, not from a first movement: a tap is a dot, and the page must not start to scroll.
    private var draw: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { touch in
                isDrawing = true
                let point = CGPoint(x: touch.location.x / scale, y: touch.location.y / scale)
                if stroke == nil, let found = page.photo(at: point) {
                    placement = found.placement
                    stroke = BrushStroke(
                        photoID: found.id, points: [], width: found.placement.photoLength(PostMetrics.brush)
                    )
                }
                if let placement { stroke?.points.append(placement.photoPoint(point)) }
            }
            .onEnded { _ in
                if let stroke { onStroke(stroke) }
                stroke = nil
                placement = nil
                isDrawing = false
            }
    }
}
