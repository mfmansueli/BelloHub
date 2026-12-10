//
//  RemoteInboxRepository+ConsentPages.swift
//  BelloHub
//

import Foundation

/// D229: the pages of her consent documents on the server (`putConsentPages`, forms-link-contract.md 7.6).
extension RemoteInboxRepository {
    func putConsentPages(_ pages: [ConsentPageUpload]) async throws -> [String] {
        let request = ConsentPagesRequest(pages: pages.map { ConsentPageWire(sha256: $0.sha256, data: $0.data) })
        let answer: ConsentPagesAnswer = try await perform("putConsentPages", request)
        return answer.missing
    }
}

private struct ConsentPagesRequest: Encodable { let pages: [ConsentPageWire] }

/// No `data` key at all for a page that only asks (the strict schema refuses a null).
private struct ConsentPageWire: Encodable {
    let sha256: String
    let data: Data?

    private enum CodingKeys: String, CodingKey { case sha256, data }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(sha256, forKey: .sha256)
        try container.encodeIfPresent(data?.base64EncodedString(), forKey: .data)
    }
}

private struct ConsentPagesAnswer: Decodable { let missing: [String] }
