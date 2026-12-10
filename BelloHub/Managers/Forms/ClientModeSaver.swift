//
//  ClientModeSaver.swift
//  BelloHub
//

import Foundation

/// Client mode's writer (P4, D240): the vault of this iPhone, the same records the mailbox files from a link
/// (`MailboxService+Consents`, `MailboxService+Forms`, `MailboxService+FormItems`), and the form's version is locked
/// once something was signed or answered on it, as a link locks it (D228). Photos and files go through the same
/// pipelines as hers. Nothing reaches the network, a log or the photo library.
@MainActor
final class ClientModeSaver: ClientModeSaving {
    private let source: @MainActor () -> (any ClientRecordRepository)?
    private let forms: FormsService?
    private let responses: FormResponseService?
    private let photos: any PhotoProcessing
    private let paper: PaperDocumentPreparer

    init(
        vault: VaultService, forms: FormsService?, responses: FormResponseService?,
        photos: any PhotoProcessing = ImageIOPhotoProcessing(),
        files: any ConsentDocumentReading = SystemConsentDocumentReader()
    ) {
        source = { vault.repository }
        self.forms = forms
        self.responses = responses
        self.photos = photos
        paper = PaperDocumentPreparer(photos: photos, files: files, combiner: PDFScannedPagesCombiner())
    }

    func prepareSelfie(_ source: Data) async throws -> Data {
        let selfie = ImageIOPhotoProcessing(
            longestSide: ConsentSignature.maxSelfieSide, thumbnailLongestSide: 160, byteTarget: 300_000
        )
        let prepared = try await selfie.process(source).image
        guard prepared.count <= ConsentSignature.maxSelfieBytes else { throw PhotoProcessingError.encodingFailed }
        return prepared
    }

    func preparePhoto(_ source: Data) async throws -> PhotoData {
        try await photos.process(source)
    }

    func preparePaperPhoto(_ source: Data) async throws -> ConsentDocument {
        try await paper.photo(source)
    }

    func prepareFile(at url: URL) async throws -> ConsentDocument {
        try await paper.file(at: url)
    }

    func consentPage(sha256: String) async -> Data? {
        try? await forms?.consentPage(sha256: sha256)?.data
    }

    func save(_ consent: ConsentRecord) async throws {
        let repository = try repository()
        try await repository.save(consent)
        if let formID = consent.consentFormID, let version = consent.textVersion {
            _ = try? await forms?.markUsed(formID: formID, version: version)
        }
        // The record under the cover reads the vault again when the answers' revision moves
        // (`ClientProfileView.answersRevision`); a consent saved here has no other signal (a UI test saw it missing).
        responses?.reload()
    }

    func save(_ filing: ClientModeFiling.FormFiling) async throws {
        let repository = try repository()
        for item in filing.photos { try await repository.save(item.photo, data: item.data) }
        for file in filing.files { _ = try await repository.importClientFile(file) }
        _ = try await repository.importFormResponse(filing.response)
        _ = try? await forms?.markUsed(formID: filing.response.formID, version: filing.response.version)
        responses?.reload()
    }

    func save(_ health: HealthForm) async throws {
        try await repository().save(health)
        responses?.reload()
    }

    private func repository() throws -> any ClientRecordRepository {
        guard let repository = source() else { throw VaultRepositoryError.unavailable }
        return repository
    }
}
