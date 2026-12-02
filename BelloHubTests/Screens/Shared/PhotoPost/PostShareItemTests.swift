//
//  PostShareItemTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing
import UIKit
import UniformTypeIdentifiers

@MainActor
@Suite("PostShareItem")
struct PostShareItemTests {
    private struct Failure: Error {}

    @MainActor private final class Drawn {
        var pages: [Int] = []
    }

    @Test("The provider hands over one JPEG, drawn when it is asked for, under a neutral name")
    func provider() async throws {
        let drawn = Drawn()
        let item = PostShareItem(id: 1) { page in
            drawn.pages.append(page)
            return Data([1, 2, 3])
        }
        let provider = item.provider()
        #expect(provider.registeredTypeIdentifiers == [UTType.jpeg.identifier])
        #expect(provider.suggestedName == "bello-hub-2")
        #expect(drawn.pages.isEmpty, "nothing is drawn before a place asks")
        let data = try await load(provider)
        #expect(data == Data([1, 2, 3]))
        #expect(drawn.pages == [1])
    }

    @Test("A picture that can't be drawn is an error, never an empty picture")
    func failure() async {
        let provider = PostShareItem(id: 0) { _ in throw Failure() }.provider()
        await #expect(throws: (any Error).self) { _ = try await load(provider) }
    }

    @Test("The sheet never offers the camera roll")
    func excluded() {
        #expect(PostShareSheet.excluded.contains(.saveToCameraRoll))
    }

    private func load(_ provider: NSItemProvider) async throws -> Data {
        try await withCheckedThrowingContinuation { continuation in
            _ = provider.loadDataRepresentation(for: .jpeg) { data, error in
                if let data { continuation.resume(returning: data) } else {
                    continuation.resume(throwing: error ?? CocoaError(.fileReadUnknown))
                }
            }
        }
    }
}
