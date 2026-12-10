//
//  ClientModeUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// What `-uiClientMode` adds to the vault for `ClientModeUITests` (P4, D240): one of her consents that asks for a
/// selfie and has her image-use words, and one of her forms with two parts (a required yes/no and a text, then a
/// signature step), none of them signed or answered by the client Ana Costa yet. Run it with `-uiSeed
/// clientWithHealth`; with `-uiRoute treatmentFlow` the consent is the one "Sign here" offers. Fictional data.
/// DEBUG only.
enum ClientModeUITestSeeding {
    static let argument = "-uiClientMode"
    static let consentFormID = id(1)
    static let formID = id(2)
    static let consentTitle = "Microneedling consent"
    static let formTitle = "Before your peel"

    private static func id(_ last: Int) -> UUID {
        UUID(uuidString: String(format: "C0FFEE00-0000-4000-8000-0000000D%04d", last)) ?? UUID()
    }

    @MainActor
    static func seedIfRequested(
        _ dependencies: AppDependencies, arguments: [String] = ProcessInfo.processInfo.arguments
    ) async {
        guard arguments.contains(argument), let repository = dependencies.vault.repository else { return }
        let made = Date().addingTimeInterval(-30 * 86_400)
        try? await repository.save(CustomForm(
            formID: consentFormID, title: consentTitle, createdAt: made, kind: .consent,
            consent: FormConsentText(
                text: "I understand how microneedling works and how to look after my skin afterwards. I agree to it.",
                asksSelfie: true, imageUse: "Photos of my treatment may be shown on social media."
            )
        ))
        try? await repository.save(CustomForm(
            formID: formID, title: formTitle,
            questions: [
                CustomFormQuestion(id: id(11), text: "About you", kind: .section, isRequired: false),
                CustomFormQuestion(
                    id: id(12), text: "Are you pregnant?", kind: .yesNo, options: [FormOption.yes, FormOption.no]
                ),
                CustomFormQuestion(id: id(13), text: "Anything I should know?", kind: .text, isRequired: false),
                CustomFormQuestion(id: id(14), text: "Today", kind: .section, isRequired: false),
                CustomFormQuestion(id: id(15), text: "I confirm my answers are true.", kind: .signature)
            ],
            createdAt: made
        ))
    }
}
#endif
