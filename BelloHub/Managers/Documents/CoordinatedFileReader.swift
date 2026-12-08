//
//  CoordinatedFileReader.swift
//  BelloHub
//

import Foundation

/// The real `CoordinatedFileReading`: the coordinated read raced against a timeout, and the system's "not
/// downloaded" errors (offline iCloud, a network error) turned into `CoordinatedFileError.needsDownload`, so the
/// screen says to connect instead of "could not open".
struct CoordinatedFileReader: CoordinatedFileReading {
    /// A form or a client list is a few megabytes: a minute is a slow connection, past it she is asked to try online.
    static let defaultTimeout = Duration.seconds(60)

    var coordinator: any FileCoordinating = SystemFileCoordinator()
    var timeout = defaultTimeout

    func read<Value: Sendable>(_ url: URL, _ body: @escaping @Sendable (URL) throws -> Value) async throws -> Value {
        let coordinator = coordinator
        let timeout = timeout
        do {
            return try await withThrowingTaskGroup(of: Value.self) { group in
                group.addTask { try await coordinator.coordinatedRead(url, body) }
                group.addTask {
                    try await Task.sleep(for: timeout)
                    throw CoordinatedFileError.needsDownload
                }
                defer { group.cancelAll() }
                guard let value = try await group.next() else { throw CoordinatedFileError.needsDownload }
                return value
            }
        } catch {
            throw Self.mapped(error)
        }
    }

    /// The errors that mean the file is still in iCloud; anything else (the importer's own) passes unchanged.
    static func mapped(_ error: any Error) -> any Error {
        let cocoa = error as NSError
        let needsDownload = cocoa.domain == NSURLErrorDomain
            || (cocoa.domain == NSCocoaErrorDomain && cocoa.code == NSUbiquitousFileUnavailableError)
        return needsDownload ? CoordinatedFileError.needsDownload : error
    }
}
