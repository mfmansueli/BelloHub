//
//  SystemFileCoordinator.swift
//  BelloHub
//

import Foundation

/// `NSFileCoordinator` and `FileManager`'s iCloud download. The security-scoped access the file importer gave is opened
/// for the read and closed right after; the blocking wait runs on a detached task, never on the main actor.
struct SystemFileCoordinator: FileCoordinating {
    func coordinatedRead<Value: Sendable>(
        _ url: URL, _ body: @escaping @Sendable (URL) throws -> Value
    ) async throws -> Value {
        // NSFileCoordinator is not marked Sendable, but cancel() is documented as callable from any thread while
        // another thread waits in coordinate(readingItemAt:); that is the only cross-thread use here.
        nonisolated(unsafe) let coordinator = NSFileCoordinator()
        return try await withTaskCancellationHandler {
            try await Task.detached(priority: .userInitiated) {
                try Self.read(url, with: coordinator, body)
            }.value
        } onCancel: {
            coordinator.cancel()
        }
    }

    private static func read<Value>(
        _ url: URL, with coordinator: NSFileCoordinator, _ body: (URL) throws -> Value
    ) throws -> Value {
        let isScoped = url.startAccessingSecurityScopedResource()
        defer { if isScoped { url.stopAccessingSecurityScopedResource() } }
        let files = FileManager.default
        if files.isUbiquitousItem(at: url) {
            try files.startDownloadingUbiquitousItem(at: url)
        }
        var coordinationError: NSError?
        var result: Result<Value, any Error>?
        coordinator.coordinate(readingItemAt: url, options: [], error: &coordinationError) { readURL in
            result = Result { try body(readURL) }
        }
        if let coordinationError { throw coordinationError }
        guard let result else { throw CocoaError(.fileReadUnknown) }
        return try result.get()
    }
}
