//
//  VaultKind.swift
//  BelloHub
//

/// The kinds of record the vault holds. Part of the encryption's associated data (`model`), so renaming a case would
/// make every sealed field of that kind unreadable: **never rename a raw value**.
enum VaultKind: String, CaseIterable, Sendable {
    case client
    case appointment
    case service
    case treatmentRecord
    case correction
    case incident
    case photo
    case healthForm
    case consent
    case sessionPlan
    /// One per client id ever registered (D42). Never deleted.
    case registration
    /// The professional's profile. One per vault.
    case profile
    case tag
    /// Which record fields and intake items she switched on. One per vault.
    case recordTemplate
    /// One version of the health form she asks. Versions are kept, never rewritten (S4).
    case healthFormTemplate
    /// One entry of a client's patch-test log (S4).
    case patchTest
    /// An extra a client can add to a service (S5).
    case addOn
    /// A product she sells or uses (S5).
    case product
    /// One of her trainings or certificates (S5).
    case credential
    /// Weekly hours, breaks, days off and buffer. One per vault (S5).
    case availability
    /// The booking page switches and its cancel and no-show policies. One per vault (S5).
    case bookingSetup
    /// One quick reply she sends clients (S5).
    case quickReply
    /// A stretch she closed in the calendar (S6). The reason is sealed.
    case timeBlock
    /// Records that a chat was opened with a message ready (S6). Owned by the client; holds no text.
    case messageLog
    /// A word she saved to reuse in one list (a technique, a preference). The name is sealed.
    case savedOption
    /// What a client sent through the check-in page, kept in the record (FT-10). Feeling and note are sealed.
    case checkin
    /// The photo in an avatar circle (PHOTO-1): hers, owned by her profile's id, or one client's, owned by the client.
    /// The picture is sealed in `blob` and `thumbnail`, like a treatment photo.
    case avatarPhoto
    /// The whole photo an avatar square was framed from (PHOTO-2), owned like the square and gone with it, for Adjust
    /// framing only. The picture is sealed in `blob`; never published.
    case avatarOriginal
    /// One version of one of her own forms (FORMS-A, D131): her questions, values, indicators and ranges. Her own
    /// words, not a client's data, so stored like `healthFormTemplate`; a used version is never rewritten.
    case customForm
    /// An individual form link she made for one client and one form version (D132). Which client it is for lives
    /// only here, never on the server.
    case formLink
    /// A client's answers to one version of one of her forms (D132), opened from the sealed mailbox. Answers sealed.
    case formResponse
    /// A form she is still building and has not saved, one per form: kept on its own so it can never be sent.
    case customFormDraft
    /// A file she keeps for a client that she did not make (D188): an exam, a report, a prescription, brought in or
    /// sent through a form link. Sealed like a consent's document (`ClientFile`).
    case clientFile
    /// A version of a treatment record that a save on another device replaced (D209), owned by the record and sealed
    /// whole, until she keeps one of the two.
    case recordConflict
    /// One small shared value (`SharedEntry`, D210): a queue decision, a chat app per client. Key and value sealed.
    case sharedEntry
    /// One page of her consent document (D227), a JPEG named by its SHA-256 (`ConsentPageItem`), sealed in `blob`.
    case consentPage
}
