//
//  CoordinatedFileError.swift
//  BelloHub
//

/// Why a coordinated read did not reach the file.
enum CoordinatedFileError: Error, Equatable, Sendable {
    /// The file is in iCloud, not on this iPhone, and could not be downloaded (offline, or past the timeout).
    case needsDownload
    /// iCloud lists the file, but this iPhone does not have it under any form of its name: it is still waiting to sync
    /// (on 2026-12-09 the owner's iCloud was full and his Mac's files never finished). Duplicating it in Files makes
    /// a copy the iPhone writes itself, which opens.
    case notOnThisIPhone
}
