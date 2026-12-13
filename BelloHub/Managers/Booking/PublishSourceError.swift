//
//  PublishSourceError.swift
//  BelloHub
//

import Foundation

/// Why a source could not give the inputs.
enum PublishSourceError: Error, Equatable {
    /// She has no profile yet (setup not finished).
    case noProfile
    /// The vault or the keys are locked.
    case locked
}
