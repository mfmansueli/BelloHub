//
//  PhotoLibrarySaveError.swift
//  BelloHub
//

/// Why the pictures are not in Photos.
enum PhotoLibrarySaveError: Error, Equatable {
    /// She said no, or the iPhone does not allow it: only the Settings app can change that.
    case refused
    /// Anything else (a full iPhone); trying again is safe, nothing was saved.
    case failed
}
