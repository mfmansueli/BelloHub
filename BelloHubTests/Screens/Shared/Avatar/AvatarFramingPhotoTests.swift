//
//  AvatarFramingPhotoTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Foundation
import Testing

@Suite("AvatarFramingPhoto")
struct AvatarFramingPhotoTests {
    private let source = Data("the-photo".utf8)
    private let pixelSize = CGSize(width: 1600, height: 1000)

    private func makePhoto(_ origin: AvatarFramingPhoto.Origin) throws -> AvatarFramingPhoto {
        let context = try #require(CGContext(
            data: nil, width: 2, height: 2, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        let preview = try #require(context.makeImage())
        return AvatarFramingPhoto(source: source, preview: preview, pixelSize: pixelSize, origin: origin)
    }

    @Test("A new photo opens centred, and Choose keeps it whole beside the square")
    func newPhoto() throws {
        let photo = try makePhoto(.new)
        let crop = photo.framing.cropRect

        #expect(photo.framing == AvatarFraming(pixelSize: pixelSize))
        #expect(photo.originalChange(choosing: crop) == .replace(AvatarPhotoOriginal(image: source, crop: crop)))
    }

    @Test("The kept original opens at her square; unchanged saves nothing, a new framing keeps the same original")
    func savedOriginal() throws {
        let saved = CGRect(x: 0.5, y: 0.1, width: 0.375, height: 0.6)
        let photo = try makePhoto(.savedOriginal(crop: saved))

        #expect(AvatarFraming.isSameCrop(photo.framing.cropRect, saved))
        #expect(photo.originalChange(choosing: photo.framing.cropRect) == nil)
        let wider = photo.framing.zoomed(to: 1).cropRect
        #expect(photo.originalChange(choosing: wider) == .keep(crop: wider), "zoomed out past the old square")
    }

    @Test("A square saved before originals were kept becomes the original once she reframes it")
    func savedSquare() throws {
        let photo = try makePhoto(.savedSquare)
        let moved = photo.framing.moved(.right).cropRect

        #expect(photo.originalChange(choosing: photo.framing.cropRect) == nil)
        #expect(photo.originalChange(choosing: moved) == .replace(AvatarPhotoOriginal(image: source, crop: moved)))
    }
}
