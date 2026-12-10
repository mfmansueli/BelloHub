//
//  CareMomentsUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// What `-uiCareMoments` adds for the P8 UI tests (D247, D248): every service suggests the consent of
/// `-uiClientMode` (run both), and one of her forms asks for photos, so "What now" offers the follow-up photos.
/// Fictional data. DEBUG only.
enum CareMomentsUITestSeeding {
    static let argument = "-uiCareMoments"
    static let photoFormID = UUID(uuidString: "C0FFEE00-0000-4000-8000-0000000E0001") ?? UUID()

    @MainActor
    static func seedIfRequested(
        _ dependencies: AppDependencies, arguments: [String] = ProcessInfo.processInfo.arguments
    ) async {
        guard arguments.contains(argument), let repository = dependencies.vault.repository else { return }
        let made = Date().addingTimeInterval(-30 * 86_400)
        try? await repository.save(CustomForm(
            formID: photoFormID, title: "Skin check",
            questions: [
                CustomFormQuestion(
                    id: UUID(uuidString: "C0FFEE00-0000-4000-8000-0000000E0011") ?? UUID(),
                    text: "Front and both profiles, in daylight", kind: .photoRequest
                )
            ],
            createdAt: made
        ))
        let services = (try? await repository.services()) ?? []
        for var service in services {
            service.suggestedConsentID = ClientModeUITestSeeding.consentFormID
            try? await repository.save(service)
        }
    }
}
#endif
