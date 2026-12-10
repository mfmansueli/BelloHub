//
//  FormsService+ConsentPages.swift
//  BelloHub
//

import Foundation

/// The pages of her consent documents (D227) in her vault, kept once each by their SHA-256.
extension FormsService {
    /// Keeps the pages of a document she attached, before the consent that shows them is saved: a consent never names
    /// a page this iPhone does not have.
    func keep(_ pages: [ConsentPageImage]) async throws {
        guard let repository = vaultRepository else { throw FormsServiceError.unavailable }
        for page in pages { try await repository.save(page) }
    }

    /// One page of her document; nil when this iPhone does not have it (yet: her other iPhone may still be sending it).
    func consentPage(sha256: String) async throws -> ConsentPageImage? {
        guard let repository = vaultRepository else { throw FormsServiceError.unavailable }
        return try await repository.consentPage(sha256: sha256)
    }
}
