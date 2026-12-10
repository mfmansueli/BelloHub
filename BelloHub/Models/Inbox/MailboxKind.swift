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
    /// One photo a client sent for a photo request of one of her forms (D188, C4): one envelope per photo, large ones
    /// kept in Cloud Storage. Filed into the visit with the answer it belongs to.
    case formPhoto
    /// One file (a PDF or a photo) a client sent for a file request (D188, C4): one envelope per file.
    case formFile
    /// A client's signature of one of her consents by link (D188, D191): name, guardian, drawing, maybe a selfie.
    case consentSignature
    /// The address of a home visit the client typed on the booking page (D236): filed on that visit, sealed.
    case address

    static let fallback = MailboxKind.intake
}
