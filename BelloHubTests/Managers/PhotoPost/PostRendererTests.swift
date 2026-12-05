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

    private func pixel(_ image: CGImage, column: Int, row: Int) throws -> [UInt8] {
        var data = [UInt8](repeating: 0, count: 4)
        let cropped = try #require(image.cropping(to: CGRect(x: column, y: row, width: 1, height: 1)))
        try data.withUnsafeMutableBytes { buffer in
            let context = try #require(CGContext(
                data: buffer.baseAddress, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            context.draw(cropped, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        }
        return data
    }

    private func difference(_ one: CGImage, _ two: CGImage, column: Int, row: Int) throws -> Int {
        let first = try pixel(one, column: column, row: row)
        let second = try pixel(two, column: column, row: row)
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
        #expect(try difference(photo, hidden, column: 150, row: 190) > 40, "the square is gone")
        #expect(try difference(photo, hidden, column: 20, row: 20) <= 3)
        #expect(try difference(photo, hidden, column: 280, row: 380) <= 3)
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
        #expect(try difference(photo, hidden, column: 150, row: 190) > 40)
        let inside = try pixel(hidden, column: 124, row: 190), outside = try pixel(hidden, column: 116, row: 190)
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

    @Test("The longest @ is drawn whole, where reading starts, clear of the mark", arguments: ["en", "ar"])
    func handle(language: String) throws {
        FontRegistry.registerAll()
        let locale = Locale(identifier: language)
        let image = try PostFixtures.image()
        func footer(handle: String?) throws -> CGImage {
            let page = PostPage(
                template: .sideBySide,
                layout: PostLayout.make(
                    .sideBySide, format: .feed, photoCount: 2, isRightToLeft: language == "ar"
                ),
                title: "", subtitle: nil, name: "", handle: handle, showsMark: true,
                pictures: (0..<2).map { PostPage.Picture(photoID: UUID(), image: image, label: "\($0)") },
                number: 1, count: 1, locale: locale
            )
            let data = try renderer.jpeg(of: PostCanvasView(page: page), size: page.layout.size)
            let drawn = try #require(UIImage(data: data)?.cgImage)
            return try #require(drawn.cropping(to: page.layout.footer))
        }
        let without = try footer(handle: nil)
        let with = try footer(handle: "@" + String(repeating: "wm", count: 15))
        // The columns the @ changed: all on its own side of the mark (about 290 px), from the footer's very edge.
        let changed = try stride(from: 0, to: with.width, by: 4).filter { column in
            try stride(from: 20, to: with.height - 20, by: 3).contains { row in
                try difference(without, with, column: column, row: row) > 60
            }
        }
        let first = try #require(changed.first), last = try #require(changed.last)
        if language == "ar" {
            #expect(last > with.width - 30 && first > 300)
        } else {
            #expect(first < 30 && last < with.width - 300)
        }
        #expect(last - first > 300, "the whole name, not its beginning")
    }

    @Test("The day is drawn on its photo, and nowhere else", arguments: ["en", "ar"])
    func date(language: String) throws {
        FontRegistry.registerAll()
        let locale = Locale(identifier: language)
        let image = try PostFixtures.image()
        let layout = PostLayout.make(.sideBySide, format: .square, photoCount: 2, isRightToLeft: language == "ar")
        func post(date: String?) throws -> CGImage {
            let page = PostPage(
                template: .sideBySide, layout: layout, title: "", subtitle: nil, name: "", showsMark: true,
                pictures: (0..<2).map {
                    PostPage.Picture(photoID: UUID(), image: image, label: "\($0)", date: $0 == 0 ? date : nil)
                },
                number: 1, count: 1, locale: locale
            )
            let data = try renderer.jpeg(of: PostCanvasView(page: page), size: page.layout.size)
            return try #require(UIImage(data: data)?.cgImage)
        }
        let without = try post(date: nil)
        let with = try post(date: "Aug 12, 2026")
        var changed: [CGPoint] = []
        for row in stride(from: 6, to: with.height - 6, by: 20) {
            for column in stride(from: 6, to: with.width - 6, by: 20)
            where try difference(without, with, column: column, row: row) > 40 {
                changed.append(CGPoint(x: column, y: row))
            }
        }
        #expect(changed.count > 20, "a label that grew with the date")
        #expect(changed.allSatisfy { layout.slots[0].clip.contains($0) })
    }

    @Test("Bytes that are not a picture are refused")
    func unreadable() async {
        await #expect(throws: PhotoProcessingError.unreadable) { try await renderer.photo(from: Data([1, 2, 3])) }
    }

    private var isSimulator: Bool {
        #if targetEnvironment(simulator)
        true
        #else
        false
        #endif
    }

    @Test("The search for faces answers on a picture without one")
    func noFace() async throws {
        // Some simulators have no inference for Vision ("Could not create inference context"): known, only there.
        try await withKnownIssue("Vision cannot run on this simulator", isIntermittent: true) {
            let faces = try await FaceRegionDetector().faces(in: PostFixtures.image())
            #expect(faces.isEmpty)
        } when: {
            isSimulator
        }
    }
}
