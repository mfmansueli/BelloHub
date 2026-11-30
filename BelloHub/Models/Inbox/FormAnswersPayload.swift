//
//  FormAnswersPayload.swift
//  BelloHub
//

import Foundation

/// The plaintext of a `form` envelope (docs/plans/forms-link-contract.md section 5): the client's answers to one
/// version of one of her forms, sealed in the browser. Only answers: the page has no points, indicators or results.
struct FormAnswersPayload: Equatable, Sendable {
    let schema: Int
    let linkID: UUID
    let formID: UUID
    let version: Int
    let localeID: String?
    let answers: [FormAnswer]
    let submittedAt: Date?

    private struct Wire: Decodable {
        let schema: Int
        let linkId: String
        let formID: String
        let version: Int
        let localeId: String?
        let answers: [FormAnswer]
        let submittedAt: String?
    }

    /// Throws `DecodingError` when the JSON is not a form payload of a schema this app reads (`_pad` is ignored).
    static func decode(_ data: Data) throws -> FormAnswersPayload {
        let wire = try JSONDecoder().decode(Wire.self, from: data)
        guard wire.schema == 1, let linkID = UUID(uuidString: wire.linkId), let formID = UUID(uuidString: wire.formID),
              wire.version >= 1
        else { throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "not a form payload")) }
        return FormAnswersPayload(
            schema: wire.schema, linkID: linkID, formID: formID, version: wire.version, localeID: wire.localeId,
            answers: wire.answers, submittedAt: wire.submittedAt.flatMap(PayloadInstant.parse)
        )
    }
}
