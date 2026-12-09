//
//  FormLinkService+ConsentPages.swift
//  BelloHub
//

import Foundation

/// D229: a consent that is her document needs its pages on the server before its link: the server refuses a link whose
/// pages it does not have. Each page goes up once (the server keeps it by its hash), so asking first which ones it
/// lacks sends nothing again for a second link or a new version that keeps the same pages.
extension FormLinkService {
    func sendPages(of content: FormLinkContent) async throws(FormLinkError) {
        guard let pages = content.consent?.document?.pages, !pages.isEmpty else { return }
        var hashes: [String] = []
        for page in pages where !hashes.contains(page.sha256) { hashes.append(page.sha256) }
        let missing = try await put(hashes.map { ConsentPageUpload(sha256: $0) })
        var uploads: [ConsentPageUpload] = []
        for hash in hashes where missing.contains(hash) {
            let image: ConsentPageImage?
            do {
                image = try await forms?.consentPage(sha256: hash)
            } catch {
                throw .vaultUnavailable
            }
            // Not on this iPhone yet (her other iPhone saved the consent and is still sending its pages).
            guard let image else { throw .formUnavailable }
            uploads.append(ConsentPageUpload(sha256: hash, data: image.data))
        }
        for batch in ConsentPageRules.batches(uploads) { _ = try await put(batch) }
    }

    private func put(_ pages: [ConsentPageUpload]) async throws(FormLinkError) -> [String] {
        do {
            return try await inbox.putConsentPages(pages)
        } catch {
            throw .server((error as? BookingRepositoryError) ?? .rejected)
        }
    }
}
