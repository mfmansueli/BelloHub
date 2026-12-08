//
//  CoordinatedFileReading.swift
//  BelloHub
//

import Foundation

/// How every importer opens a file the system's file importer returned (forms-flows P0 item 3). A file in iCloud
/// Drive may not be on this iPhone yet: it is downloaded first, and the read goes through file coordination so it
/// waits for the download instead of failing with "could not open". Without internet, or past the timeout, it throws
/// `CoordinatedFileError.needsDownload`. The importer's own checks (size, type) run inside `body`, off the main actor;
/// errors `body` throws come out unchanged.
protocol CoordinatedFileReading: Sendable {
    func read<Value: Sendable>(_ url: URL, _ body: @escaping @Sendable (URL) throws -> Value) async throws -> Value
}
