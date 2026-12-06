//
//  FormItemPayload.swift
//  BelloHub
//

import Foundation

/// The plaintext of a `formPhoto` or `formFile` envelope (D188, C4; forms-link-contract.md section 5): one photo or one
/// file a client sent for one request of one of her forms, sealed on its own in the browser, so a failed one is sent
/// again alone. `questionID` names the request and `index` its place (0, 1, …). The answer envelope (`form`) lists
/// every item it expects (`FormAnswersPayload.items`). Only the JSON shape, the type and the size are checked here.
struct FormItemPayload: Equatable, Sendable {
    let isPhoto: Bool
    let linkID: UUID
    let questionID: UUID
    let index: Int
    /// A photo's purpose, as the request asked (Before when the page did not say).
    let purpose: PhotoKind?
    /// A file's name as the client's phone had it; nil for a photo.
    let fileName: String?
    /// MIME type: "image/jpeg" for a photo; for a file, one of `FormRequestRules.fileContentTypes`.
    let contentType: String
    let data: Data
    let submittedAt: Date?

    enum Failure: Error, Equatable {
        case notAnObject
        case wrongSchema
        case badIDs
        case wrongType
        case noData
        case tooBig
    }

    /// The longest file name kept; a longer one is cut.
    static let fileNameLimit = 120

    /// Reads schema 1 of a `formPhoto` (`isPhoto`) or `formFile` plaintext. Throws `Failure` otherwise.
    static func decode(_ data: Data, isPhoto: Bool) throws(Failure) -> FormItemPayload {
        guard let object = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else {
            throw .notAnObject
        }
        guard let schema = object["schema"] as? Int, schema == 1 else { throw .wrongSchema }
        guard let linkID = (object["linkId"] as? String).flatMap(UUID.init(uuidString:)),
              let questionID = (object["questionID"] as? String).flatMap(UUID.init(uuidString:)),
              let index = object["index"] as? Int, (0..<FormRequestRules.maxItemsPerForm).contains(index)
        else { throw .badIDs }
        let type = (object["contentType"] as? String ?? "").lowercased()
        let accepted = isPhoto
            ? type == FormRequestRules.photoContentType
            : FormRequestRules.fileContentTypes.contains(type)
        guard accepted else { throw .wrongType }
        guard let encoded = object["data"] as? String, let bytes = Data(base64Encoded: encoded), !bytes.isEmpty
        else { throw .noData }
        guard bytes.count <= (isPhoto ? FormRequestRules.maxPhotoBytes : FormRequestRules.maxFileBytes) else {
            throw .tooBig
        }
        let name = (object["fileName"] as? String).map { String($0.prefix(fileNameLimit)) }
        return FormItemPayload(
            isPhoto: isPhoto, linkID: linkID, questionID: questionID, index: index,
            purpose: isPhoto ? (object["purpose"] as? String).flatMap(PhotoKind.init(rawValue:)) ?? .before : nil,
            fileName: isPhoto ? nil : name, contentType: type, data: bytes,
            submittedAt: (object["submittedAt"] as? String).flatMap(PayloadInstant.parse)
        )
    }
}
