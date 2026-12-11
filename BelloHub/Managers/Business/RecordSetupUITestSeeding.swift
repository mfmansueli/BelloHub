//
//  RecordSetupUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// UI-test states of track B (master build plan): record setup and options. `-uiRecordSetup full` adds two lines
/// about the client to What to record (one in Important to know), her allergies list with one archived word, and two
/// products, so What to record, the thing sheets, the new-client form's lines (D336) and About's link (D337) show full
/// screens. `-uiRecordSetup thingOff` does the same and switches the aftercare and Come back in off (D336). Called by
/// `UITestSeeding.seedIfRequested`; the track fills only this file. DEBUG only.
enum RecordSetupUITestSeeding {
    static let argument = "-uiRecordSetup"
    static let nameLineKey = RecordFieldSetting.customKeyPrefix + "B2000000-0000-4000-8000-000000000001"
    static let skinLineKey = RecordFieldSetting.customKeyPrefix + "B2000000-0000-4000-8000-000000000002"
    /// The last product on the list, so MR-S1 can bring the list into view.
    static let lastProductID = UUID(uuidString: "B2000000-0000-4000-8000-0000000000A2") ?? UUID()

    @MainActor
    static func seedIfRequested(
        _ dependencies: AppDependencies, options: LaunchOptions,
        arguments: [String] = ProcessInfo.processInfo.arguments
    ) async {
        guard let index = arguments.firstIndex(of: argument), let repository = dependencies.vault.repository
        else { return }
        let mode = arguments.dropFirst(index + 1).first ?? "full"
        let now = Date()
        let profession = dependencies.profile.profile?.professions.first ?? .esthetician
        var template = dependencies.profile.template ?? RecordTemplate(fields: [], updatedAt: now)
        template.fields += [
            RecordFieldSetting(
                profession: profession, key: nameLineKey, customName: "Como gosta de ser chamada", isOn: true,
                place: .client
            ),
            RecordFieldSetting(
                profession: profession, key: skinLineKey, customName: "Tipo de pele", isOn: true, kind: .choice,
                options: ["Seca", "Mista", "Oleosa"], place: .client, showsInImportant: true
            )
        ]
        if mode == "thingOff" { template.switchedOffThings = ["aftercare", "nextSession"] }
        template.updatedAt = now
        try? await dependencies.profile.saveTemplate(template)
        let allergies = ["Látex", "Lidocaína", "Dipirona", "Níquel"].enumerated().map { position, name in
            SavedOption(context: .allergy, name: name, position: position, isArchived: name == "Níquel", createdAt: now)
        }
        try? await repository.save(allergies)
        try? await repository.save([
            Product(name: "Ácido mandélico", category: .serum, position: 0),
            Product(id: Self.lastProductID, name: "Sérum calmante", category: .serum, position: 1)
        ])
    }
}
#endif
