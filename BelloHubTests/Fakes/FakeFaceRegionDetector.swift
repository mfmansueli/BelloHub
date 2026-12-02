//
//  FakeFaceRegionDetector.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Synchronization

/// Answers each search with the next list; the last one repeats. An empty script fails.
final class FakeFaceRegionDetector: FaceRegionDetecting {
    static let face = FaceRegion(
        face: TurnedBox(center: CGPoint(x: 0.5, y: 0.5), size: CGSize(width: 0.4, height: 0.5), angle: 0),
        eyes: TurnedBox(center: CGPoint(x: 0.5, y: 0.45), size: CGSize(width: 0.35, height: 0.12), angle: 0)
    )

    private let answers: [[FaceRegion]]
    private let count = Mutex(0)

    var searches: Int { count.withLock { $0 } }

    init(_ answers: [[FaceRegion]]) {
        self.answers = answers
    }

    func faces(in photo: CGImage) async throws -> [FaceRegion] {
        let index = count.withLock { value -> Int in
            defer { value += 1 }
            return value
        }
        guard let last = answers.last else { throw PhotoProcessingError.unreadable }
        return answers.indices.contains(index) ? answers[index] : last
    }
}
