//
//  InMemoryClientRecordRepository+ConsentPages.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// `ConsentPageRepository` in memory.
extension InMemoryClientRecordRepository {
    func consentPage(sha256: String) -> ConsentPageImage? {
        formLinkMemory.pagesBySHA[sha256]
    }

    func save(_ page: ConsentPageImage) {
        guard formLinkMemory.pagesBySHA[page.sha256] == nil else { return }
        formLinkMemory.pagesBySHA[page.sha256] = page
        changes.notify()
    }
}
#endif
