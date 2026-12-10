//
//  SignatureStrokesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

@Suite("SignatureStrokes")
struct SignatureStrokesTests {
    private let size = CGSize(width: 300, height: 100)

    @Test("A dot is not a signature; a line long enough is")
    func ink() {
        var strokes = SignatureStrokes()
        strokes.add(CGPoint(x: 10, y: 10), in: size, startsStroke: true)
        #expect(!strokes.hasInk)
        strokes.add(CGPoint(x: 150, y: 50), in: size, startsStroke: false)
        #expect(strokes.hasInk)
    }

    @Test("Points are kept in the pad's unit square, clamped at the edges")
    func unitPoints() {
        var strokes = SignatureStrokes()
        strokes.add(CGPoint(x: 600, y: -20), in: size, startsStroke: true)
        #expect(strokes.strokes.first?.first == CGPoint(x: 1, y: 0))
    }

    @Test("A new touch starts a new stroke; Clear empties the pad")
    func strokesAndClear() {
        var strokes = SignatureStrokes()
        strokes.add(CGPoint(x: 10, y: 10), in: size, startsStroke: true)
        strokes.add(CGPoint(x: 20, y: 10), in: size, startsStroke: false)
        strokes.add(CGPoint(x: 50, y: 50), in: size, startsStroke: true)
        #expect(strokes.strokes.count == 2)
        strokes.clear()
        #expect(strokes.strokes.isEmpty && !strokes.hasInk)
    }

    @Test("The kept picture is a PNG under the size limit")
    func renders() throws {
        var strokes = SignatureStrokes()
        strokes.add(CGPoint(x: 10, y: 50), in: size, startsStroke: true)
        strokes.add(CGPoint(x: 290, y: 50), in: size, startsStroke: false)
        let png = try #require(SignatureImageRenderer.png(strokes: strokes.strokes))
        #expect(png.starts(with: [0x89, 0x50, 0x4E, 0x47]))
        #expect(png.count <= ConsentSignature.maxDrawingBytes)
        #expect(SignatureImageRenderer.png(typedName: "Ana Costa") != nil)
    }
}
