//
//  SystemFileCoordinator.swift
//  BelloHub
//

import Foundation

/// `NSFileCoordinator` and `FileManager`'s iCloud download. The security-scoped access the file importer gave is opened
/// for the read and closed right after; the blocking wait runs on a detached task, never on the main actor.
///
/// An iCloud file this iPhone refuses under the path the importer gave is opened under its other Unicode name
/// (`FileNameNormalization`): the bytes are copied to a file of the app's own for the read and deleted right after.
/// When no name opens, the read says the file is not on this iPhone yet (`CoordinatedFileError.notOnThisIPhone`),
/// never a bare "could not open".
struct SystemFileCoordinator: FileCoordinating {
    /// More than any importer takes (forms 25 MB, documents and lists less), so a bigger file still says it is too
    /// large.
    static let maximumBytes = 64 * 1024 * 1024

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
        let isInICloud = files.isUbiquitousItem(at: url)
        coordinator.coordinate(readingItemAt: url, options: [], error: &coordinationError) { readURL in
            result = Result { try readEvenUnderItsOtherName(readURL, isInICloud: isInICloud, body) }
        }
        if let coordinationError { throw coordinationError }
        guard let result else { throw CocoaError(.fileReadUnknown) }
        return try result.get()
    }

    /// Reads `url`; an iCloud file that is not there under this path is read under its other Unicode name, through a
    /// copy of the app's own that is deleted once `body` returns.
    private static func readEvenUnderItsOtherName<Value>(
        _ url: URL, isInICloud: Bool, _ body: (URL) throws -> Value
    ) throws -> Value {
        let files = FileManager.default
        guard isInICloud, !files.isReadableFile(atPath: url.path) else { return try body(url) }
        for path in FileNameNormalization.alternatives(of: url.path) {
            guard let data = bytes(atExactPath: path) else { continue }
            let folder = files.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
            try files.createDirectory(at: folder, withIntermediateDirectories: true)
            defer { try? files.removeItem(at: folder) }
            let copy = folder.appendingPathComponent(url.lastPathComponent)
            try data.write(to: copy, options: [.completeFileProtection])
            return try body(copy)
        }
        throw CoordinatedFileError.notOnThisIPhone
    }

    /// The file's bytes, opened by these exact UTF-8 bytes: `URL` and `FileManager` rewrite a path's accents to one
    /// form, which is the form that was refused. Nil when it does not open; a file past `maximumBytes` is cut there,
    /// and the reader's own size check refuses it.
    private static func bytes(atExactPath path: String) -> Data? {
        let descriptor = path.withCString { open($0, O_RDONLY) }
        guard descriptor >= 0 else { return nil }
        let handle = FileHandle(fileDescriptor: descriptor, closeOnDealloc: true)
        return try? handle.read(upToCount: maximumBytes + 1)
    }

}
