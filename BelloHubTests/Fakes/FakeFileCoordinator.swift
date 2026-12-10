//
//  FakeFileCoordinator.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// A coordinator that reads at once, fails with a given error, or waits until it is cancelled (an iCloud download
/// that never finishes).
struct FakeFileCoordinator: FileCoordinating {
    enum Outcome: Sendable {
        case reads
        case fails(NSError)
        case neverFinishes
    }

    let outcome: Outcome

    func coordinatedRead<Value: Sendable>(
        _ url: URL, _ body: @escaping @Sendable (URL) throws -> Value
    ) async throws -> Value {
        switch outcome {
        case .reads:
            return try body(url)
        case .fails(let error):
            throw error
        case .neverFinishes:
            try await Task.sleep(for: .seconds(600))
            return try body(url)
        }
    }
}
