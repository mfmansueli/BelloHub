//
//  FormConsentText.swift
//  BelloHub
//

import Foundation

/// What a consent by link asks the client to sign (D188 G, D227): her words, copied as they are from her paper, PDF or
/// Word (no AI; Bello Hub writes no consent text), or her own document as pages (`attachment`); and, when she wants,
/// a separate image-use tick in her own words. `hash` covers all that is signed (`ConsentTextHash.signed`).
/// Changing what is signed is new content, so a used consent gets a new version and a signed copy always keeps what it
/// signed (D228); the selfie, initials and "ask again" choices are not signed words, so they change the version in
/// place. Its version is the form's (`CustomForm.version`).
struct FormConsentText: Hashable, Codable, Sendable {
    /// The most a consent text may hold: about ten printed pages. The server refuses more.
    static let maxCharacters = 20_000
    /// Her image-use words: one or two sentences. The server's `CONSENT.imageUseChars`.
    static let maxImageUseCharacters = 500

    let text: String
    let hash: String
    /// D191: a selfie taken at the moment of signing. Required for aesthetic injectables (she cannot switch it off),
    /// suggested on for tattoo and PMU, off for the rest; she can switch it per consent. The profession rule lives in
    /// the profession catalog (`consentSelfie`); this is the choice of this consent.
    var asksSelfie: Bool
    /// D227: her own words for a separate image-use tick; nil when she does not ask. The client may sign without it.
    let imageUse: String?
    /// D227: her own document, shown as its pages; nil for a consent of words.
    let attachment: ConsentAttachment?
    /// D227: the client initials every page of the document. Only with an attachment.
    var asksInitials: Bool
    /// D228 (A24a): when this version was saved, she asked the clients who signed an earlier one to sign it again.
    var asksSignedAgain: Bool

    init(
        text: String, asksSelfie: Bool = false, imageUse: String? = nil, attachment: ConsentAttachment? = nil,
        asksInitials: Bool = false, asksSignedAgain: Bool = false
    ) {
        let normalized = ConsentTextHash.normalized(text)
        let words = imageUse.map(ConsentTextHash.normalized).flatMap { $0.isEmpty ? nil : $0 }
        self.text = normalized
        self.imageUse = words
        self.attachment = attachment
        hash = ConsentTextHash.signed(
            text: normalized, imageUse: words, pageHashes: attachment?.pages.map(\.sha256) ?? []
        )
        self.asksSelfie = asksSelfie
        self.asksInitials = attachment != nil && asksInitials
        self.asksSignedAgain = asksSignedAgain
    }

    private enum CodingKeys: String, CodingKey {
        case text, hash, asksSelfie, imageUse, attachment, asksInitials, asksSignedAgain
    }

    /// A consent stored before D227 has words only: no image use, no document, nothing asked again.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        text = try container.decode(String.self, forKey: .text)
        hash = try container.decode(String.self, forKey: .hash)
        asksSelfie = try container.decodeIfPresent(Bool.self, forKey: .asksSelfie) ?? false
        imageUse = try container.decodeIfPresent(String.self, forKey: .imageUse)
        attachment = try container.decodeIfPresent(ConsentAttachment.self, forKey: .attachment)
        asksInitials = try container.decodeIfPresent(Bool.self, forKey: .asksInitials) ?? false
        asksSignedAgain = try container.decodeIfPresent(Bool.self, forKey: .asksSignedAgain) ?? false
    }

    /// The stored hash still matches what is stored (a damaged or hand-made copy does not).
    var isIntact: Bool {
        hash == ConsentTextHash.signed(
            text: text, imageUse: imageUse, pageHashes: attachment?.pages.map(\.sha256) ?? []
        )
    }

    /// Nothing to sign yet: no words and no document.
    var isEmpty: Bool { text.isEmpty && attachment == nil }
}
