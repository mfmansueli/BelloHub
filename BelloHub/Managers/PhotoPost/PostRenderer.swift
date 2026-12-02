//
//  PostRenderer.swift
//  BelloHub
//

import CoreImage
import CoreImage.CIFilterBuiltins
import ImageIO
import SwiftUI

/// The default renderer: ImageIO reads, Core Image blurs, `ImageRenderer` draws the post and ImageIO writes it.
struct PostRenderer: PostRendering {
    nonisolated static let quality = 0.92
    /// The blur, in thicknesses of the area: at this strength the features are gone and only the skin tone is left.
    nonisolated static let blurStrength: CGFloat = 0.28
    /// The mask grows past the area by this part of its thickness, and fades over it, so the area itself is whole.
    nonisolated static let feather: CGFloat = 0.08

    func photo(from data: Data) async throws -> CGImage {
        try await Task.detached(priority: .userInitiated) {
            guard let source = CGImageSourceCreateWithData(data as CFData, nil),
                  let image = ImageIOPhotoProcessing.scaledImage(source, side: ImageIOPhotoProcessing.maximumSide)
            else { throw PhotoProcessingError.unreadable }
            return image
        }.value
    }

    func hiding(_ areas: [HiddenArea], in photo: CGImage) async throws -> CGImage {
        guard !areas.isEmpty else { return photo }
        return try await Task.detached(priority: .userInitiated) {
            try Self.blur(areas, in: photo)
        }.value
    }

    func jpeg(of post: some View, size: CGSize) throws -> Data {
        let renderer = ImageRenderer(content: post.environment(\.isStaticRendering, true))
        renderer.scale = 1
        renderer.isOpaque = true
        renderer.proposedSize = ProposedViewSize(size)
        guard let image = renderer.cgImage,
              let data = ImageIOPhotoProcessing.jpeg(image, quality: Self.quality) else {
            throw PhotoProcessingError.encodingFailed
        }
        return data
    }

    // MARK: - Private

    /// The areas share one blur, as strong as the thickest of them asks for: a blur per area would show a seam where
    /// two overlap.
    private nonisolated static func blur(_ areas: [HiddenArea], in photo: CGImage) throws -> CGImage {
        let width = CGFloat(photo.width)
        let thickness = (areas.map(\.thickness).max() ?? 0) * width
        guard let shape = mask(areas, width: photo.width, height: photo.height) else {
            throw PhotoProcessingError.encodingFailed
        }
        let source = CIImage(cgImage: photo)
        // Squares first, then the blur over them: a plain blur can be partly undone.
        let squares = CIFilter.pixellate()
        squares.inputImage = source.clampedToExtent()
        squares.center = CGPoint(x: source.extent.midX, y: source.extent.midY)
        squares.scale = Float(max(2, thickness * blurStrength / 2))
        let blurred = CIFilter.gaussianBlur()
        blurred.inputImage = squares.outputImage
        blurred.radius = Float(max(2, thickness * blurStrength))
        let softMask = CIFilter.gaussianBlur()
        softMask.inputImage = CIImage(cgImage: shape).clampedToExtent()
        softMask.radius = Float(max(1, thickness * feather / 3))
        let blend = CIFilter.blendWithMask()
        blend.inputImage = blurred.outputImage
        blend.backgroundImage = source
        blend.maskImage = softMask.outputImage
        // Software: never a GPU texture that outlives the screen, and the same pixels on every iPhone.
        let context = CIContext(options: [.useSoftwareRenderer: true, .cacheIntermediates: false])
        guard let output = blend.outputImage,
              let image = context.createCGImage(output, from: source.extent) else {
            throw PhotoProcessingError.encodingFailed
        }
        return image
    }

    /// White where the photo is blurred, black elsewhere.
    private nonisolated static func mask(_ areas: [HiddenArea], width: Int, height: Int) -> CGImage? {
        guard let context = CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue
        ) else { return nil }
        context.setFillColor(gray: 0, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.setFillColor(gray: 1, alpha: 1)
        context.setStrokeColor(gray: 1, alpha: 1)
        // Photo units: from the top left corner, one unit a photo width.
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: CGFloat(width), y: -CGFloat(width))
        for area in areas {
            let grown = area.thickness * feather
            switch area {
            case .band(let box):
                fill(box, grown: grown, in: context) { rect in
                    CGPath(
                        roundedRect: rect, cornerWidth: min(rect.width, rect.height) / 2,
                        cornerHeight: min(rect.width, rect.height) / 2, transform: nil
                    )
                }
            case .oval(let box):
                fill(box, grown: grown, in: context) { CGPath(ellipseIn: $0, transform: nil) }
            case .stroke(let stroke):
                draw(stroke, grown: grown, in: context)
            }
        }
        return context.makeImage()
    }

    private nonisolated static func fill(
        _ box: TurnedBox, grown: CGFloat, in context: CGContext, path: (CGRect) -> CGPath
    ) {
        context.saveGState()
        context.translateBy(x: box.center.x, y: box.center.y)
        context.rotate(by: box.angle)
        let rect = CGRect(
            x: -box.size.width / 2, y: -box.size.height / 2, width: box.size.width, height: box.size.height
        )
        context.addPath(path(rect.insetBy(dx: -grown, dy: -grown)))
        context.fillPath()
        context.restoreGState()
    }

    private nonisolated static func draw(_ stroke: BrushStroke, grown: CGFloat, in context: CGContext) {
        guard let first = stroke.points.first else { return }
        context.setLineWidth(stroke.width + 2 * grown)
        context.setLineCap(.round)
        context.setLineJoin(.round)
        context.move(to: first)
        // A tap is a dot: a line to itself draws its round cap.
        if stroke.points.count == 1 { context.addLine(to: first) }
        stroke.points.dropFirst().forEach { context.addLine(to: $0) }
        context.strokePath()
    }
}
