//
//  SwiftDataClientRecordRepository+ConsentPages.swift
//  BelloHub
//

import Foundation

/// `ConsentPageRepository` in the vault: one item per page, the JPEG sealed in `blob` (D227).
extension SwiftDataClientRecordRepository {
    func consentPage(sha256: String) throws -> ConsentPageImage? {
        let id = ConsentPageImage.id(of: sha256)
        guard let stored = try item(kind: .consentPage, id: id), let blob = stored.blob else { return nil }
        let data: Data
        do {
            data = try codec.openData(blob, model: VaultKind.consentPage.rawValue, id: id, field: "image")
        } catch let error as VaultError {
            throw error
        } catch {
            throw VaultRepositoryError.unreadable
        }
        let page = ConsentPageImage(data: data)
        // A damaged copy is not the page the consent names: as if this iPhone did not have it.
        return page.sha256 == sha256 ? page : nil
    }

    func save(_ page: ConsentPageImage) throws {
        if let stored = try item(kind: .consentPage, id: page.id), stored.blob != nil { return }
        try upsert(ConsentPageItem(id: page.id, sha256: page.sha256, byteCount: page.data.count))
        guard let stored = try item(kind: .consentPage, id: page.id) else { throw VaultRepositoryError.notFound }
        stored.blob = try codec.sealData(page.data, model: VaultKind.consentPage.rawValue, id: page.id, field: "image")
        try commit()
    }
}
