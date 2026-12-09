//
//  ConsentPageRepository.swift
//  BelloHub
//

import Foundation

/// The pages of her consent documents (D227), kept once each by their SHA-256 however many versions show them.
/// Composed into `ClientRecordRepository` like the other focused protocols; they go with the vault (`wipeEverything`).
protocol ConsentPageRepository: Sendable {
    /// The page with this hash, decrypted; nil when this iPhone does not have it (yet).
    func consentPage(sha256: String) async throws -> ConsentPageImage?
    /// Keeps the page. Keeping one already kept changes nothing.
    func save(_ page: ConsentPageImage) async throws
}
