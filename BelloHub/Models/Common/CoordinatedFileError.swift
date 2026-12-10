//
//  CoordinatedFileError.swift
//  BelloHub
//

import Foundation

/// Why a coordinated read did not reach the file (`CoordinatedFileReading`), and what every importer says about it:
/// the form import, the client list, a consent's document and a client file all read through the same reader, so a
/// file stuck in iCloud says the same thing wherever she chose it (2026-12-10: only the form import said it, the
/// others a bare "could not open"). One owner for those words: `notice`.
enum CoordinatedFileError: Error, Equatable, Sendable {
    /// The file is in iCloud, not on this iPhone, and could not be downloaded (offline, or past the timeout).
    case needsDownload
    /// iCloud lists the file, but this iPhone does not have it under any form of its name: it is still waiting to sync
    /// (on 2026-12-09 the owner's iCloud was full and his Mac's files never finished). Duplicating it in Files makes
    /// a copy the iPhone writes itself, which opens.
    case notOnThisIPhone

    /// The iCloud reason behind a failed read; nil for any other error (too large, wrong type), which keeps the
    /// importer's own words.
    init?(_ error: any Error) {
        guard let error = error as? CoordinatedFileError else { return nil }
        self = error
    }

    /// What the importer says, with the way out: connect, or free up iCloud space or duplicate the file.
    var notice: LocalizedStringResource {
        switch self {
        case .needsDownload: LocalizedStringResource("formImport.error.needsInternet")
        case .notOnThisIPhone: LocalizedStringResource("formImport.error.notOnThisIPhone")
        }
    }
}
