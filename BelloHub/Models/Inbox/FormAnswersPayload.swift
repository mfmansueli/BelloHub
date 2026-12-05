//
//  FormAnswersPayload.swift
//  BelloHub
//

import Foundation

/// The plaintext of a `form` envelope (docs/plans/forms-link-contract.md section 5): the client's answers to one
/// version of one of her forms, sealed in the browser. Only answers: the page has no points, indicators or results.
/// D188: a form with photo or file requests also lists the items the page sent on their own (`items`, one
/// `formPhoto` / `formFile` envelope each, sent before this one) and the client's authorization (`authorization`).
struct FormAnswersPayload: Equatable, Sendable {
    /// One photo or file the page sealed in its own envelope for this answer.
    struct Item: Equatable, Sendable {
        /// The item id of its envelope.
        let itemID: UUID
        let questionID: UUID
        let isPhoto: Bool
    }

    /// The proof that the client ticked the authorization box before sending photos or files (D188, C3): which
    /// version of the box's words she saw and when she ticked it.
    struct Authorization: Equatable, Sendable {
        let textVersion: String
        let agreedAt: Date
    }

    let schema: Int
    let linkID: UUID
    let formID: UUID
    let version: Int
    let localeID: String?
    let answers: [FormAnswer]
    let submittedAt: Date?
    var items: [Item] = []
    var authorization: Authorization?

    private struct Wire: Decodable {
        struct WireItem: Decodable {
            let itemId: String
            let questionID: String
            let kind: String
        }

        struct WireAuthorization: Decodable {
            let textVersion: String
            let agreedAt: String
        }

        let schema: Int
        let linkId: String
        let formID: String
        let version: Int
        let localeId: String?
        let answers: [FormAnswer]
        let submittedAt: String?
        let items: [WireItem]?
        let authorization: WireAuthorization?
    }

    /// Throws `DecodingError` when the JSON is not a form payload of a schema this app reads (`_pad` is ignored). An
    /// item with an unknown kind or a broken id is left out; an authorization without a readable date is none.
    static func decode(_ data: Data) throws -> FormAnswersPayload {
        let wire = try JSONDecoder().decode(Wire.self, from: data)
        guard wire.schema == 1, let linkID = UUID(uuidString: wire.linkId), let formID = UUID(uuidString: wire.formID),
              wire.version >= 1
        else { throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "not a form payload")) }
        let items = (wire.items ?? []).prefix(FormRequestRules.maxItemsPerForm).compactMap { item -> Item? in
            guard let itemID = UUID(uuidString: item.itemId), let questionID = UUID(uuidString: item.questionID),
                  item.kind == "photo" || item.kind == "file"
            else { return nil }
            return Item(itemID: itemID, questionID: questionID, isPhoto: item.kind == "photo")
        }
        let authorization = wire.authorization.flatMap { proof in
            PayloadInstant.parse(proof.agreedAt).map { Authorization(textVersion: proof.textVersion, agreedAt: $0) }
        }
        return FormAnswersPayload(
            schema: wire.schema, linkID: linkID, formID: formID, version: wire.version, localeID: wire.localeId,
            answers: wire.answers, submittedAt: wire.submittedAt.flatMap(PayloadInstant.parse), items: Array(items),
            authorization: authorization
        )
    }
}
