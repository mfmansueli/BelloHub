//
//  FileCoordinating.swift
//  BelloHub
//

import Foundation

/// The system's file coordination, behind a protocol so `CoordinatedFileReader`'s timeout and error mapping are tested
/// with a fake (iCloud cannot be faked in the simulator).
protocol FileCoordinating: Sendable {
    /// Starts the download of an iCloud item not on this iPhone, then reads it through a coordinated read, which waits
    /// for the download. A cancelled task ends the wait.
    func coordinatedRead<Value: Sendable>(
        _ url: URL, _ body: @escaping @Sendable (URL) throws -> Value
    ) async throws -> Value
}
