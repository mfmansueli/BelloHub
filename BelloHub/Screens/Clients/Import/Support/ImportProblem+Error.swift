//
//  ImportProblem+Error.swift
//  BelloHub
//

import Foundation

extension ImportProblem {
    /// The problem a failed read of her list, or a failed save, shows: what really happened, so the way out is the
    /// right one. Out of space only when the error (or one under it) says so; the store's own errors as themselves;
    /// anything else is "try again".
    static func saving(_ error: any Error) -> ImportProblem {
        switch error as? VaultRepositoryError {
        case .unreadable?: .listUnreadable
        case .unavailable?: .unavailable
        default: isOutOfSpace(error as NSError) ? .storageFull : .saveFailed
        }
    }

    /// What a spreadsheet that did not open shows: a file still in iCloud says so, as in every importer; anything else
    /// (unreadable, too large) is the file's own problem.
    static func opening(_ error: any Error) -> ImportProblem {
        CoordinatedFileError(error).map(ImportProblem.fileInICloud) ?? .fileUnreadable
    }

    /// What reading her list for the preview shows, before anything is saved. Only the problems importing would hit
    /// too: a passing one (the app locking for a moment) says nothing, since Import reads the list again.
    static func reading(_ error: any Error) -> ImportProblem? {
        switch saving(error) {
        case .listUnreadable: .listUnreadable
        case .unavailable: .unavailable
        default: nil
        }
    }

    /// ENOSPC, Cocoa's out-of-space write, SQLite's "database or disk is full": SwiftData wraps the last two in a Core
    /// Data error, so the errors under it are read too, a few levels deep.
    private static func isOutOfSpace(_ error: NSError, depth: Int = 0) -> Bool {
        switch (error.domain, error.code) {
        case (NSCocoaErrorDomain, CocoaError.fileWriteOutOfSpace.rawValue),
             (NSPOSIXErrorDomain, Int(ENOSPC)),
             (sqliteDomain, sqliteFull):
            return true
        default:
            break
        }
        if (error.userInfo[sqliteDomain] as? Int) == sqliteFull { return true }
        guard depth < 4 else { return false }
        return error.underlyingErrors.contains { isOutOfSpace($0 as NSError, depth: depth + 1) }
    }

    /// Core Data's `NSSQLiteErrorDomain`, spelled out so this pure rule does not import Core Data.
    private static let sqliteDomain = "NSSQLiteErrorDomain"
    /// SQLITE_FULL.
    private static let sqliteFull = 13
}
