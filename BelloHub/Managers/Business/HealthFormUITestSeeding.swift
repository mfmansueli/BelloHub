//
//  HealthFormUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// What `-uiHealthForms` adds to the vault for the health form answer page's UI tests (D172): two health forms the
/// seeded client Ana Costa answered from the booking page. One for herself a month ago, and one filled in yesterday by
/// a parent for someone under 18, so the page shows its minor line. The ids are fixed so a test can tap each row on
/// Documents. Run it with `-uiSeed clientWithHealth`. Fictional data. DEBUG only.
enum HealthFormUITestSeeding {
    static let argument = "-uiHealthForms"
    static let adultFormID = UUID(uuidString: "C0FFEE00-0000-4000-8000-00000000B001") ?? UUID()
    static let minorFormID = UUID(uuidString: "C0FFEE00-0000-4000-8000-00000000B002") ?? UUID()

    @MainActor
    static func seedIfRequested(
        _ dependencies: AppDependencies, arguments: [String] = ProcessInfo.processInfo.arguments
    ) async {
        guard arguments.contains(argument), let repository = dependencies.vault.repository else { return }
        let now = Date()
        let adult = HealthForm(
            id: adultFormID, clientID: UITestSeeding.healthClientID, formVersion: 1, filledBy: .client,
            isForMinor: false, signedAt: now.addingTimeInterval(-30 * 86_400),
            answers: [
                "allergies": .choices(["fragrance"]), "medication": .yes, "pregnancy": .no,
                "skinConditions": .choices(["rosacea"]), "notes": .text("Skin sensitive to the sun")
            ]
        )
        let minor = HealthForm(
            id: minorFormID, clientID: UITestSeeding.healthClientID, formVersion: 1, filledBy: .client,
            isForMinor: true, signedAt: now.addingTimeInterval(-86_400),
            answers: ["allergies": .choices(["fragrance"]), "medication": .no, "pregnancy": .no],
            minorName: "Bia Costa"
        )
        _ = try? await repository.importHealthForm(adult)
        _ = try? await repository.importHealthForm(minor)
    }
}
#endif
