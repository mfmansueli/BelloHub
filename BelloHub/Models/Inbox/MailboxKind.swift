//
//  MailboxKind.swift
//  BelloHub
//

/// What a sealed envelope carries (docs/06-PRIVACY-SECURITY.md section 3.4). The kind is in the clear on the server
/// (it bounds the size) and inside the AAD, so a swapped kind does not open.
enum MailboxKind: String, PersistedEnum {
    /// A health form the client filled in her browser.
    case intake
    /// How she feels after the visit, maybe with a photo.
    case checkin
    /// A copy or deletion request (D30).
    case datarequest
    /// A client's answers to one of her own forms, through an individual link (D132).
    case form
    /// A small photo of herself the client sent after booking (D177): her avatar when she has none, else an offer.
    case avatar

    static let fallback = MailboxKind.intake
}
