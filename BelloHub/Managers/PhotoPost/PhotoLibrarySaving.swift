//
//  PhotoLibrarySaving.swift
//  BelloHub
//

import Foundation

/// Puts finished posts in the iPhone's Photos (D143n). Add-only: the app can never read, change or delete what is
/// there, and it is only ever handed a drawn post, never a photo of the vault.
protocol PhotoLibrarySaving: Sendable {
    /// Saves every picture or none. The first time, the system asks her. Throws `PhotoLibrarySaveError`.
    func save(_ pictures: [Data]) async throws
}
