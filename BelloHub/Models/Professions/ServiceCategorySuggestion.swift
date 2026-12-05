//
//  ServiceCategorySuggestion.swift
//  BelloHub
//

/// A ready-made category of a profession's services ("Face", "Body", "Hair removal" for an esthetician), in one
/// language. The key is the same in every language; a suggested service names its category by key
/// (`ServiceConcept.category`). A category no chosen service uses is never created: it exists only as the word on her
/// services (`ServiceCategoryRules`).
struct ServiceCategorySuggestion: Identifiable, Hashable, Codable, Sendable {
    let key: String
    let name: String

    var id: String { key }

    /// The category `key` names among `categories`; the first one for a key it does not know (a service of an earlier
    /// version, or none), and an empty one when there is none at all. One owner, so the setup's groups and the saved
    /// services always agree.
    static func resolve(_ key: String?, in categories: [ServiceCategorySuggestion]) -> ServiceCategorySuggestion {
        categories.first { $0.key == key } ?? categories.first ?? ServiceCategorySuggestion(key: "", name: "")
    }
}
