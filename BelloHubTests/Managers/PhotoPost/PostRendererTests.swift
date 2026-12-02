//
//  PostRendererTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import ImageIO
import SwiftUI
import Testing
import UIKit

@MainActor
@Suite("PostRenderer")
struct PostRendererTests {
    private let renderer = PostRenderer()

    private func pixel(_ image: CGImage, x: Int, y: Int) throws -> [UInt8] {
        var data = [UInt8](repeating: 0, count: 4)
        let cropped = try #require(image.cropping(to: CGRect(x: x, y: y, width: 1, height: 1)))
        try data.withUnsafeMutableBytes { buffer in
            let context = try #require(CGContext(
                data: buffer.baseAddress, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            context.draw(cropped, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        }
        return data
    }

    private func difference(_ one: CGImage, _ two: CGImage, x: Int, y: Int) throws -> Int {
        let first = try pixel(one, x: x, y: y), second = try pixel(two, x: x, y: y)
        return zip(first, second).map { abs(Int($0) - Int($1)) }.max() ?? 0
    }

    @Test("A hidden area is blurred, the rest keeps its pixels, and the size stays")
    func blur() async throws {
        let photo = try PostFixtures.image()
        // The dark square is at (120...180, 160...220): the area covers it and no more.
        let area = HiddenArea.band(TurnedBox(
            center: CGPoint(x: 0.5, y: 190 / 300), size: CGSize(width: 0.5, height: 0.4), angle: 0
        ))
        let hidden = try await renderer.hiding([area], in: photo)
        #expect(hidden.width == photo.width && hidden.height == photo.height)
        #expect(try difference(photo, hidden, x: 150, y: 190) > 40, "the square is gone")
        #expect(try difference(photo, hidden, x: 20, y: 20) <= 3)
        #expect(try difference(photo, hidden, x: 280, y: 380) <= 3)
    }

    @Test("The edge of the square is gone too, under every kind of area", arguments: [
        HiddenArea.oval(TurnedBox(
            center: CGPoint(x: 0.5, y: 190 / 300), size: CGSize(width: 0.5, height: 0.5), angle: 0.4
        )),
        HiddenArea.stroke(BrushStroke(
            photoID: UUID(), points: [CGPoint(x: 0.5, y: 190 / 300)], width: 0.5
        ))
    ])
    func kinds(area: HiddenArea) async throws {
        let photo = try PostFixtures.image()
        let hidden = try await renderer.hiding([area], in: photo)
        #expect(try difference(photo, hidden, x: 150, y: 190) > 40)
        let step = try difference(hidden, hidden, x: 122, y: 190)
        #expect(step == 0)
        let inside = try pixel(hidden, x: 124, y: 190), outside = try pixel(hidden, x: 116, y: 190)
        let edge = zip(inside, outside).map { abs(Int($0) - Int($1)) }.max() ?? 0
        #expect(edge < 60, "the square's edge is no longer sharp (it was over 120)")
    }

    @Test("Nothing to hide gives the photo back")
    func nothing() async throws {
        let photo = try PostFixtures.image()
        #expect(try await renderer.hiding([], in: photo) === photo)
    }

    @Test("The picture has exactly the format's pixels and no metadata", arguments: PostFormat.allCases)
    func jpeg(format: PostFormat) throws {
        let data = try renderer.jpeg(
            of: Color.red.frame(width: format.size.width, height: format.size.height), size: format.size
        )
        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        let properties = try #require(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any])
        #expect(properties[kCGImagePropertyPixelWidth] as? Int == Int(format.size.width))
        #expect(properties[kCGImagePropertyPixelHeight] as? Int == Int(format.size.height))
        #expect(properties[kCGImagePropertyGPSDictionary] == nil)
        #expect(properties[kCGImagePropertyMakerAppleDictionary] == nil)
        let tiff = properties[kCGImagePropertyTIFFDictionary] as? [CFString: Any]
        #expect(tiff?[kCGImagePropertyTIFFMake] == nil && tiff?[kCGImagePropertyTIFFDateTime] == nil)
        let exif = properties[kCGImagePropertyExifDictionary] as? [CFString: Any]
        #expect(exif?[kCGImagePropertyExifDateTimeOriginal] == nil)
    }

    @Test("Bytes that are not a picture are refused")
    func unreadable() async {
        await #expect(throws: PhotoProcessingError.unreadable) { try await renderer.photo(from: Data([1, 2, 3])) }
    }

    @Test("The search for faces answers on a picture without one")
    func noFace() async throws {
        #expect(try await FaceRegionDetector().faces(in: PostFixtures.image()).isEmpty)
    }
}
