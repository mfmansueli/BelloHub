//
//  ClientModeFactories.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

// Factories for the client-mode tests (P4, D240).

let clientModeClientID = makeID(500)

let clientModePage = ConsentAttachmentPage(
    sha256: String(repeating: "c", count: 64), width: 1240, height: 1600, byteCount: 1000
)

/// A consent with the knobs client mode reads: a selfie, her image-use words, a document with initials.
func makeClientModeConsent(
    asksSelfie: Bool = true, imageUse: String? = nil, pages: [ConsentAttachmentPage] = [],
    asksInitials: Bool = false, text: String = "I agree to the peel.", usedAt: Date? = formsNow
) -> CustomForm {
    CustomForm(
        formID: makeID(810), version: 2, title: "Peel consent", createdAt: formsNow, usedAt: usedAt, kind: .consent,
        consent: FormConsentText(
            text: text, asksSelfie: asksSelfie, imageUse: imageUse,
            attachment: pages.isEmpty ? nil : ConsentAttachment(fileName: "peel.pdf", pages: pages),
            asksInitials: asksInitials
        )
    )
}

/// A form of two parts: a required yes/no and an optional text under "About you", a photo request and a signature
/// under "Today".
func makeClientModeForm() -> CustomForm {
    CustomForm(
        formID: makeID(820), version: 3, title: "Before the peel",
        questions: [
            CustomFormQuestion(id: makeID(821), text: "About you", kind: .section, isRequired: false),
            CustomFormQuestion(
                id: makeID(822), text: "Any allergies?", kind: .yesNo, options: [FormOption.yes, FormOption.no]
            ),
            CustomFormQuestion(id: makeID(823), text: "Anything else?", kind: .text, isRequired: false),
            CustomFormQuestion(id: makeID(824), text: "Today", kind: .section, isRequired: false),
            CustomFormQuestion(
                id: makeID(825), text: "The area", kind: .photoRequest,
                photo: FormPhotoRequest(purpose: .before, count: 2)
            ),
            CustomFormQuestion(id: makeID(826), text: "I confirm what I wrote.", kind: .signature)
        ],
        createdAt: formsNow, usedAt: formsNow
    )
}

func makeClientModeRequest(_ form: CustomForm, name: String = "Ana Costa") -> ClientModeRequest {
    ClientModeRequest(clientID: clientModeClientID, clientName: name, form: form)
}

/// Everything a consent asks, done.
func makeCompleteConsentState(selfie: Bool = true) -> ClientModeConsentState {
    var state = ClientModeConsentState()
    state.agrees = true
    state.name = "Ana Costa"
    state.drawing = tinySignaturePNG
    if selfie { state.selfie = Data([0xFF, 0xD8, 0xFF]) }
    return state
}

let clientModePhoto = PhotoData(image: Data([1, 2, 3]), thumbnail: Data([4]))
