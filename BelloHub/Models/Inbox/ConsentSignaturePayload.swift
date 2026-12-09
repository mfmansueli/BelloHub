//
//  ConsentSignaturePayload.swift
//  BelloHub
//

import Foundation

/// The plaintext of a `consentSignature` envelope (D188 G4, D191; forms-link-contract.md section 7.3): the client
/// read her consent (`version`, `textHash`: the words the page showed), ticked "I have read and agree", typed her
/// full name (for a minor, the guardian's name and relation) and drew her signature; a selfie when the consent asked
/// for one. Only the shape and the sizes are checked here; whether the hash is the one of a version she has is the
/// consent package's rule (F6).
struct ConsentSignaturePayload: Equatable, Sendable {
    /// Where it was signed: her consent link, or (G7, D200) the booking whose page asked for it after the health form.
    enum Origin: Equatable, Sendable {
        case link(UUID)
        case booking(String)
    }

    let origin: Origin
    let consentID: UUID
    let version: Int
    let textHash: String
    let localeID: String?
    let signedName: String
    let guardian: ConsentGuardian?
    /// The drawing, a PNG.
    let signaturePNG: Data
    /// The front-camera photo, a JPEG.
    let selfieJPEG: Data?
    let agreedAt: Date?
    let submittedAt: Date?
    /// D227: the pages of her document the client initialled, in order; empty when none were asked.
    var initials: [ConsentInitial] = []
    /// D227: her image-use tick, yes or no; nil when the consent did not ask.
    var imageUse: Bool?

    enum Failure: Error, Equatable {
        case notAnObject
        case wrongSchema
        case badIDs
        case badHash
        case noName
        case badGuardian
        case noSignature
        case tooBig
        case badInitials
    }

    /// Reads schema 1. Throws `Failure` when the JSON is not a signature, or a part is missing or too big.
    static func decode(_ data: Data) throws(Failure) -> ConsentSignaturePayload {
        guard let object = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else {
            throw .notAnObject
        }
        guard let schema = object["schema"] as? Int, schema == 1 else { throw .wrongSchema }
        guard let origin = origin(of: object),
              let consentID = (object["consentID"] as? String).flatMap(UUID.init(uuidString:)),
              let version = object["version"] as? Int, version >= 1
        else { throw .badIDs }
        guard let hash = object["textHash"] as? String, ConsentTextHash.isWellFormed(hash) else { throw .badHash }
        let name = trimmedName(object["signedName"])
        guard !name.isEmpty else { throw .noName }
        let guardian = try guardian(object["guardian"])
        guard let drawing = (object["signaturePng"] as? String).flatMap({ Data(base64Encoded: $0) }), !drawing.isEmpty
        else { throw .noSignature }
        let selfie = (object["selfieJpeg"] as? String).flatMap { Data(base64Encoded: $0) }
        guard drawing.count <= ConsentSignature.maxDrawingBytes,
              (selfie?.count ?? 0) <= ConsentSignature.maxSelfieBytes
        else { throw .tooBig }
        return ConsentSignaturePayload(
            origin: origin, consentID: consentID, version: version, textHash: hash,
            localeID: object["localeId"] as? String, signedName: name, guardian: guardian, signaturePNG: drawing,
            selfieJPEG: selfie, agreedAt: (object["agreedAt"] as? String).flatMap(PayloadInstant.parse),
            submittedAt: (object["submittedAt"] as? String).flatMap(PayloadInstant.parse),
            initials: try initials(object["initials"]), imageUse: object["imageUse"] as? Bool
        )
    }

    /// The most pages a document has (`ConsentPageRules.maxPages`); more initials than that are not a signature's.
    private static func initials(_ value: Any?) throws(Failure) -> [ConsentInitial] {
        guard let value, !(value is NSNull) else { return [] }
        guard let list = value as? [[String: Any]], list.count <= ConsentPageRules.maxPages else { throw .badInitials }
        var seen = Set<Int>()
        var initials: [ConsentInitial] = []
        for entry in list {
            guard let page = entry["page"] as? Int, (0..<ConsentPageRules.maxPages).contains(page),
                  seen.insert(page).inserted,
                  let at = (entry["at"] as? String).flatMap(PayloadInstant.parse)
            else { throw .badInitials }
            initials.append(ConsentInitial(page: page, at: at))
        }
        return initials.sorted { $0.page < $1.page }
    }

    /// What the consent record keeps of it (sealed): the drawing and the selfie, together.
    var signature: ConsentSignature {
        ConsentSignature(drawing: signaturePNG, selfie: selfieJPEG)
    }

    /// A link id, or else a booking id; never both read as one, so a booking's signature cannot pose as a link's.
    private static func origin(of object: [String: Any]) -> Origin? {
        if let link = object["linkId"], !(link is NSNull) {
            return (link as? String).flatMap(UUID.init(uuidString:)).map(Origin.link)
        }
        guard let booking = (object["bookingId"] as? String)?.trimmingCharacters(in: .whitespaces), !booking.isEmpty
        else { return nil }
        return .booking(booking)
    }

    /// The link it was signed on; nil for a booking's consent.
    var linkID: UUID? {
        if case .link(let id) = origin { return id }
        return nil
    }

    private static func trimmedName(_ value: Any?) -> String {
        let name = (value as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return String(BidiIsolate.withoutDirectionMarks(name).prefix(ConsentGuardian.nameLimit))
    }

    private static func guardian(_ value: Any?) throws(Failure) -> ConsentGuardian? {
        guard let value, !(value is NSNull) else { return nil }
        guard let object = value as? [String: Any], let relation = object["relation"] as? String else {
            throw .badGuardian
        }
        let name = trimmedName(object["name"])
        guard !name.isEmpty else { throw .badGuardian }
        return ConsentGuardian(name: name, relation: ConsentGuardianRelation(persisted: relation))
    }
}
