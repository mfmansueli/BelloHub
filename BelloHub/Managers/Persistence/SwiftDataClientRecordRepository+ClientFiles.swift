//
//  SwiftDataClientRecordRepository+ClientFiles.swift
//  BelloHub
//

import Foundation
import SwiftData

/// `ClientFileRepository` in the vault: label and bytes sealed (`ClientFile.sensitiveKeys`).
extension SwiftDataClientRecordRepository {
    func clientFiles(for clientID: UUID) throws -> [ClientFile] {
        try values(ClientFile.self, from: items(kind: .clientFile, ownerID: clientID))
            .sorted { ($0.createdAt, $0.id.uuidString) > ($1.createdAt, $1.id.uuidString) }
    }

    func save(_ file: ClientFile) throws {
        try upsert(file)
        try commit()
    }

    @discardableResult
    func importClientFile(_ file: ClientFile) throws -> Bool {
        guard try item(kind: .clientFile, id: file.id) == nil else { return false }
        try upsert(file)
        try commit()
        return true
    }

    func deleteClientFile(id: UUID) throws {
        let found = try copies(kind: .clientFile, id: id)
        guard !found.isEmpty else { return }
        delete(found)
        try commit()
    }
}
