//
//  FaceHidingRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Foundation
import Testing

@Suite("FaceHidingRules")
struct FaceHidingRulesTests {
    @Test("Each choice hides its own thing and nothing else")
    func areas() {
        let face = FakeFaceRegionDetector.face
        let stroke = BrushStroke(photoID: UUID(), points: [CGPoint(x: 0.1, y: 0.1)], width: 0.1)
        #expect(FaceHidingRules.areas(for: .none, faces: [face], strokes: [stroke]).isEmpty)
        #expect(FaceHidingRules.areas(for: .eyes, faces: [face], strokes: [stroke]) == [.band(face.eyes)])
        #expect(FaceHidingRules.areas(for: .face, faces: [face, face], strokes: []).count == 2)
        #expect(FaceHidingRules.areas(for: .brush, faces: [face], strokes: [stroke]) == [.stroke(stroke)])
    }

    @Test("She is told when a face is missing, in all the photos or in some")
    func notices() {
        #expect(FaceHidingRules.notice(for: .eyes, faceCounts: [1, 2]) == nil)
        #expect(FaceHidingRules.notice(for: .eyes, faceCounts: [0, 0]) == .notFound)
        #expect(FaceHidingRules.notice(for: .face, faceCounts: [1, 0]) == .someNotFound)
        #expect(FaceHidingRules.notice(for: .brush, faceCounts: [0, 0]) == nil)
    }
}
