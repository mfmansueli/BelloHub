//
//  ConsentByLinkFactories.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

// Factories for the consent-by-link tests (D188 G, D191).

/// A one-pixel PNG, the smallest drawing the page could send.
let tinySignaturePNG = Data(
    base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGD4DwABBAEAwS2OUAAAAABJRU5ErkJggg=="
) ?? Data()

func makeConsentForm(
    text: String = "I agree to the microneedling procedure.", version: Int = 1, asksSelfie: Bool = true,
    usedAt: Date? = formsNow
) -> CustomForm {
    CustomForm(
        formID: makeID(800), version: version, title: "Microneedling consent", createdAt: formsNow, usedAt: usedAt,
        kind: .consent, consent: FormConsentText(text: text, asksSelfie: asksSelfie)
    )
}

func makeConsentLink(form: CustomForm = makeConsentForm(), clientID: UUID = makeID(500)) -> FormLink {
    FormLink(
        id: makeID(801), clientID: clientID, target: FormLinkTarget(form), title: form.title, questionCount: 0,
        createdAt: formsNow, expiresAt: FormLinkRules.expiry(createdAt: formsNow), formKind: .consent
    )
}

/// The JSON the page seals (forms-link-contract.md 7.3).
func makeSignatureJSON(
    form: CustomForm = makeConsentForm(), link: FormLink = makeConsentLink(), changes: [String: Any] = [:]
) -> [String: Any] {
    var object: [String: Any] = [
        "schema": 1, "linkId": link.wireID, "consentID": form.formID.uuidString.lowercased(),
        "version": form.version, "textHash": form.consent?.hash ?? "", "localeId": "en",
        "signedName": "Marina Costa", "signaturePng": tinySignaturePNG.base64EncodedString(),
        "selfieJpeg": Data([0xFF, 0xD8, 0xFF]).base64EncodedString(),
        "agreedAt": "2026-12-10T17:02:00.000Z", "submittedAt": "2026-12-10T17:02:30.000Z"
    ]
    object.merge(changes) { _, new in new }
    return object
}

func makeSignaturePayload(
    form: CustomForm = makeConsentForm(), link: FormLink = makeConsentLink(), changes: [String: Any] = [:]
) throws -> ConsentSignaturePayload {
    let data = try JSONSerialization.data(withJSONObject: makeSignatureJSON(form: form, link: link, changes: changes))
    return try ConsentSignaturePayload.decode(data)
}
