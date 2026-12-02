//
//  FakePostRenderer.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI

/// Reads real pictures and records what it was asked to hide and to draw.
@MainActor
final class FakePostRenderer: PostRendering {
    private(set) var openedCount = 0
    private(set) var hidden: [[HiddenArea]] = []
    private(set) var sizes: [CGSize] = []
    var failsDrawing = false

    func photo(from data: Data) async throws -> CGImage {
        openedCount += 1
        return try await PostRenderer().photo(from: data)
    }

    func hiding(_ areas: [HiddenArea], in photo: CGImage) async throws -> CGImage {
        hidden.append(areas)
        return photo
    }

    func jpeg(of post: some View, size: CGSize) throws -> Data {
        if failsDrawing { throw PhotoProcessingError.encodingFailed }
        sizes.append(size)
        return Data([1])
    }
}
