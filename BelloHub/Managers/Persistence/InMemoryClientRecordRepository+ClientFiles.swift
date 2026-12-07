//
//  InMemoryClientRecordRepository+ClientFiles.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// `ClientFileRepository` in memory.
extension InMemoryClientRecordRepository {
    func clientFiles(for clientID: UUID) -> [ClientFile] {
        formLinkMemory.filesByID.values.filter { $0.clientID == clientID }
            .sorted { ($0.createdAt, $0.id.uuidString) > ($1.createdAt, $1.id.uuidString) }
    }

    func save(_ file: ClientFile) {
        formLinkMemory.filesByID[file.id] = file
        changes.notify()
    }

    @discardableResult
    func importClientFile(_ file: ClientFile) -> Bool {
        guard formLinkMemory.filesByID[file.id] == nil else { return false }
        formLinkMemory.filesByID[file.id] = file
        changes.notify()
        return true
    }

    func deleteClientFile(id: UUID) {
        guard formLinkMemory.filesByID.removeValue(forKey: id) != nil else { return }
        changes.notify()
    }
}
#endif
