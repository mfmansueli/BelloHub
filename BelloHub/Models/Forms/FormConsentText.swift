//
//  FormConsentText.swift
//  BelloHub
//

import Foundation

/// The words of a consent by link (D188, G): hers, copied as they are from her paper, PDF or Word (no AI; Bello Hub
/// writes no consent text), with the hash of exactly those words (`ConsentTextHash`). Changing the words is new
/// content, so a used consent gets a new version (`CustomFormRules.edited`) and a signed copy always keeps the text
/// it signed. Its version is the form's (`CustomForm.version`).
struct FormConsentText: Hashable, Codable, Sendable {
    /// The most a consent text may hold: about ten printed pages. The server refuses more.
    static let maxCharacters = 20_000

    let text: String
    let hash: String
    /// D191: a selfie taken at the moment of signing. Required for aesthetic injectables (she cannot switch it off),
    /// suggested on for tattoo and PMU, off for the rest; she can switch it per consent. The profession rule lives in
    /// the profession catalog (`consentSelfie`); this is the choice of this consent.
    var asksSelfie: Bool

    init(text: String, asksSelfie: Bool = false) {
        let normalized = ConsentTextHash.normalized(text)
        self.text = normalized
        hash = ConsentTextHash.hash(of: normalized)
        self.asksSelfie = asksSelfie
    }

    /// The stored hash still matches the stored words (a damaged or hand-made copy does not).
    var isIntact: Bool { ConsentTextHash.hash(of: text) == hash }

    var isEmpty: Bool { text.isEmpty }
}
