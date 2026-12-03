//
//  PhotoTakenDateTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import ImageIO
import Testing
import UIKit

@Suite("PhotoTakenDate")
struct PhotoTakenDateTests {
    private let utc = TimeZone(secondsFromGMT: 0) ?? .current
    private let saoPaulo = TimeZone(secondsFromGMT: -3 * 3_600) ?? .current
    /// 2026-11-20 14:30:00 UTC.
    private let moment = Date(timeIntervalSince1970: 1_795_185_000)

    private func makeJPEG(original: String?, offset: String? = nil) throws -> Data {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { context in
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        }
        var exif: [CFString: Any] = [kCGImagePropertyExifUserComment: "x"]
        exif[kCGImagePropertyExifDateTimeOriginal] = original
        exif[kCGImagePropertyExifOffsetTimeOriginal] = offset
        let data = NSMutableData()
        let destination = try #require(CGImageDestinationCreateWithData(data, "public.jpeg" as CFString, 1, nil))
        let properties = [kCGImagePropertyExifDictionary: exif] as CFDictionary
        CGImageDestinationAddImage(destination, try #require(image.cgImage), properties)
        #expect(CGImageDestinationFinalize(destination))
        return data as Data
    }

    @Test("The moment is read from the picture, on her clock when it names no offset")
    func fromThePicture() throws {
        let plain = try makeJPEG(original: "2026:11:20 14:30:00")
        #expect(PhotoTakenDate.read(from: plain, timeZone: utc) == moment)
        #expect(PhotoTakenDate.read(from: plain, timeZone: saoPaulo) == moment.addingTimeInterval(3 * 3_600))
        let offset = try makeJPEG(original: "2026:11:20 15:30:00", offset: "+01:00")
        #expect(PhotoTakenDate.read(from: offset, timeZone: saoPaulo) == moment)
    }

    @Test("A picture without a date, or with one nobody can read, says nothing")
    func nothing() throws {
        #expect(try PhotoTakenDate.read(from: makeJPEG(original: nil), timeZone: utc) == nil)
        #expect(PhotoTakenDate.read(from: Data([1, 2, 3]), timeZone: utc) == nil)
        for text in ["", "0000:00:00 00:00:00", "2026-11-20", "    :  :     :  :  "] {
            #expect(PhotoTakenDate.date(original: text, offset: nil, timeZone: utc) == nil, "\(text)")
        }
        #expect(PhotoTakenDate.date(original: "2026:11:20 14:30:00", offset: "?", timeZone: utc) == moment)
    }

    @Test("Nothing else is kept: the stored picture has no date either")
    func notStored() async throws {
        let source = try makeJPEG(original: "2026:11:20 14:30:00")
        let stored = try await ImageIOPhotoProcessing().process(source)
        #expect(PhotoTakenDate.read(from: stored.image, timeZone: utc) == nil)
        #expect(PhotoTakenDate.read(from: stored.thumbnail, timeZone: utc) == nil)
    }
}
