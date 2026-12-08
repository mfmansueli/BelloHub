//
//  CoordinatedFileError.swift
//  BelloHub
//

/// Why a coordinated read did not reach the file.
enum CoordinatedFileError: Error, Equatable, Sendable {
    /// The file is in iCloud, not on this iPhone, and could not be downloaded (offline, or past the timeout).
    case needsDownload
}
