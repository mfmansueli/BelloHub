//
//  FakeInboxRepository+ConsentPages.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// D229: keeps the pages that carry data and answers the hashes it still lacks, like the server.
extension FakeInboxRepository {
    func putConsentPages(_ pages: [ConsentPageUpload]) async throws -> [String] {
        pageCalls.append(pages)
        for page in pages { if let data = page.data { storedPages[page.sha256] = data } }
        return pages.map(\.sha256).filter { storedPages[$0] == nil }
    }
}
