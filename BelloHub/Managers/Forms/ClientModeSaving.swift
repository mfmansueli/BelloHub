//
//  ClientModeSaving.swift
//  BelloHub
//

import Foundation

/// Where client mode keeps what the client did (P4, D240): her vault, never a server. Behind a protocol so the client
/// mode screens are tested with a fake that writes nothing.
@MainActor
protocol ClientModeSaving: AnyObject {
    /// The selfie as a consent keeps it: at most `ConsentSignature.maxSelfieSide` px, a JPEG with no metadata.
    func prepareSelfie(_ source: Data) async throws -> Data
    /// A photo for a form's photo request, through the photo pipeline (2048 px, no metadata, a thumbnail).
    func preparePhoto(_ source: Data) async throws -> PhotoData
    /// A photo of a paper for a file request, kept like a file she adds herself.
    func preparePaperPhoto(_ source: Data) async throws -> ConsentDocument
    /// A file she chose for a file request (a PDF or a picture), up to `ConsentDocument.maximumBytes`.
    func prepareFile(at url: URL) async throws -> ConsentDocument
    /// One page of her consent's document (D227), read from her vault; nil when this iPhone does not have it.
    func consentPage(sha256: String) async -> Data?
    /// Keeps the signed consent in the client's record and locks the version signed (D228).
    func save(_ consent: ConsentRecord) async throws
    /// Keeps the answer, its photos and its files in the client's record and locks the version answered.
    func save(_ filing: ClientModeFiling.FormFiling) async throws
    /// Keeps the health form the client updated here (D252) in her record.
    func save(_ health: HealthForm) async throws
}
