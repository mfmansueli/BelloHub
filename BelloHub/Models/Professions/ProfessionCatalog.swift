//
//  ProfessionCatalog.swift
//  BelloHub
//

import Foundation

/// The professions and their suggested tags and record fields in one language
/// (`Resources/Professions/<localization>.json`, docs/07-LOCALIZATION.md section 5). Data, not code. The suggested
/// services follow the business country instead, so they are in `ServiceCatalog`.
/// Pure: the bundle loader that finds the file is in `Managers/Locale/`.
struct ProfessionCatalog: Sendable, Equatable {
    enum LoadError: Error, Equatable {
        case malformed
        case empty
        case missingResource
    }

    let localization: String
    /// `needs_review` until a native reader signs the text off; information, not a gate (D41).
    let status: String
    let entries: [ProfessionEntry]

    func entry(for profession: ProfessionID) -> ProfessionEntry? {
        entries.first { $0.id == profession }
    }

    /// Entries in the order the onboarding grid shows them.
    var professions: [ProfessionID] { entries.map(\.id) }

    /// The selfie rule of a consent by link for her professions (D191): the strictest of them.
    func consentSelfie(for professions: [ProfessionID]) -> ConsentSelfieRule {
        .strictest(professions.compactMap { entry(for: $0)?.consentSelfie })
    }

    /// Decodes one catalog file. An entry whose id this version does not know is dropped rather than turned into
    /// `other`, so an old app never shows a newer profession twice.
    static func decode(_ data: Data) throws -> ProfessionCatalog {
        struct File: Decodable {
            let localization: String
            let status: String?
            let professions: [RawEntry]
        }
        struct RawEntry: Decodable {
            let id: String
            let name: String
            let plural: String
            let categories: [ServiceCategorySuggestion]?
            let tags: [SuggestedTag]
            let fields: [SuggestedField]
            let intake: [String]
            let reactionTags: [String]?
            let aftercareTags: [String]?
            let consentSelfie: String?
            let clientTerm: String?
            let photoPresets: [ProfessionPhotoPreset]?
            let fileSuggestions: [ProfessionFileSuggestion]?
        }
        let file: File
        do {
            file = try JSONDecoder().decode(File.self, from: data)
        } catch {
            throw LoadError.malformed
        }
        let entries: [ProfessionEntry] = file.professions.compactMap { raw in
            guard let id = ProfessionID(rawValue: raw.id) else { return nil }
            return ProfessionEntry(
                id: id, name: raw.name, plural: raw.plural, categories: raw.categories ?? [], tags: raw.tags,
                fields: raw.fields, intake: raw.intake.compactMap(IntakeItem.init(rawValue:)),
                reactionTags: raw.reactionTags ?? [], aftercareTags: raw.aftercareTags ?? [],
                // A catalog written before D191 or 12.5 reads as no selfie and "clients"; an unknown value the same.
                consentSelfie: raw.consentSelfie.flatMap(ConsentSelfieRule.init(rawValue:)) ?? .off,
                clientTerm: raw.clientTerm.flatMap(ClientTerm.init(rawValue:)),
                photoPresets: raw.photoPresets ?? [], fileSuggestions: raw.fileSuggestions ?? []
            )
        }
        guard !entries.isEmpty else { throw LoadError.empty }
        return ProfessionCatalog(localization: file.localization, status: file.status ?? "needs_review",
                                 entries: entries)
    }
}
