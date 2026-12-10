//
//  MailboxMessage.swift
//  BelloHub
//

import Foundation

/// A sealed item that is not a health form, opened on the phone: a check-in after a visit or a copy/deletion request
/// (docs/06-PRIVACY-SECURITY.md section 3.4). It is shown in the inbox until she marks it handled; only then is it
/// acknowledged (deleted) on the server. It lives in memory, never in `UserDefaults`: a check-in may carry a photo.
struct MailboxMessage: Identifiable, Equatable, Sendable {
    enum Content: Equatable, Sendable {
        /// `good`, `okay`, `irritated` or `reaction`, with her note; the photo is JPEG bytes.
        case checkin(feeling: String, note: String?, photo: Data?)
        /// `copy` or `delete`, with the name and phone she typed.
        case dataRequest(request: String, name: String, phone: String, note: String?)
    }

    let id: String
    let bookingId: String
    let content: Content
    let receivedAt: Date
    let submittedAt: Date?
    /// Whose it is, once the phone (or she) worked it out; nil while nothing is sure.
    var match: MailboxClientMatch?
    /// D82: who it looks like (the booking's phone matches a client), until she confirms or chooses.
    var likely: MailboxClientMatch?
    /// SEC-04: a data request whose typed phone is neither the client's number nor the booking's.
    var numberMismatch = false

    /// What the phone worked out, replacing what it knew before (never what she chose: `MailboxService.assign`).
    mutating func apply(_ finding: MailboxClientFinding) {
        match = finding.match
        likely = finding.likely
        numberMismatch = finding.numberMismatch
    }

    /// The most a phone field takes (the engine's own limit): more is no number.
    static let phoneLimit = 64

    /// The phone as it is shown and compared. The compare reads past hidden marks, so the card must not draw other
    /// digits than the ones that were compared. A cut text ends in "…", which no number has.
    private static func phone(_ typed: String) -> String {
        let text = BidiIsolate.withoutDirectionMarks(typed)
        guard text.utf16.count > phoneLimit else { return text }
        var shown = ""
        for character in text {
            guard shown.utf16.count + String(character).utf16.count <= phoneLimit else { break }
            shown.append(character)
        }
        return shown + "…"
    }

    /// Reads a `checkin` or `datarequest` plaintext. Nil when the JSON is not one of them.
    static func decode(
        _ data: Data, kind: MailboxKind, id: String, bookingId: String, receivedAt: Date
    ) -> MailboxMessage? {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        let submitted = (object["submittedAt"] as? String).flatMap(PayloadInstant.parse)
        switch kind {
        case .checkin:
            guard let feeling = object["feeling"] as? String else { return nil }
            let photo = (object["photoJpeg"] as? String).flatMap { Data(base64Encoded: $0) }
            return MailboxMessage(
                id: id, bookingId: bookingId,
                content: .checkin(feeling: feeling, note: object["note"] as? String, photo: photo),
                receivedAt: receivedAt, submittedAt: submitted
            )
        case .datarequest:
            guard let request = object["request"] as? String else { return nil }
            return MailboxMessage(
                id: id, bookingId: bookingId,
                content: .dataRequest(
                    request: request, name: BidiIsolate.withoutDirectionMarks(object["name"] as? String ?? ""),
                    phone: phone(object["phone"] as? String ?? ""), note: object["note"] as? String
                ),
                receivedAt: receivedAt, submittedAt: submitted
            )
        case .intake, .form, .avatar, .formPhoto, .formFile, .consentSignature, .address:
            return nil
        }
    }
}
