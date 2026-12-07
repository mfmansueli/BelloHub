//
//  SetupFold.swift
//  BelloHub
//

import Foundation

/// What a finished setup adds to a vault that already holds her work: a second iPhone, a reinstall, or the setup run
/// again (D207, X4 in docs/plans/multi-device-2026-12.md). Her answers (the profile) are stored; a suggested service or
/// tag she already has by name is left out, so a setup never doubles her list; her record template stays as she made
/// it. On an empty vault everything is written, as before. Pure: both repositories use it.
enum SetupFold {
    struct Writes: Equatable, Sendable {
        let profile: ProfessionalProfile
        let services: [Service]
        let tags: [Tag]
        /// Nil when she already has one.
        let template: RecordTemplate?
    }

    static func writes(
        for result: OnboardingResult, services: [Service], tags: [Tag], hasTemplate: Bool
    ) -> Writes {
        let serviceIDs = Set(services.map(\.id))
        let serviceKeys = Set(services.map(key))
        let tagIDs = Set(tags.map(\.id))
        let tagNames = Set(tags.map { fold($0.name) })
        return Writes(
            profile: result.profile,
            // The same id is the same service (her own row kept its id): stored again. Another id with a name she
            // already has is a second copy of it.
            services: result.services.filter { serviceIDs.contains($0.id) || !serviceKeys.contains(key($0)) },
            tags: result.tags.filter { tagIDs.contains($0.id) || !tagNames.contains(fold($0.name)) },
            template: hasTemplate ? nil : result.template
        )
    }

    private static func key(_ service: Service) -> String {
        "\(service.kind ?? .service)|\(fold(service.name))"
    }

    private static func fold(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    }
}
