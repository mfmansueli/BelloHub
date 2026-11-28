//
//  ServiceCategoryChoice.swift
//  BelloHub
//

import Foundation

/// The service form's category list (D108): what "New category" does with the name she typed, which row of the
/// list carries the check mark, and what the list and the form hold after she renames or deletes a category there
/// (PICK-2). A category is the same one ignoring case and accents (`ServiceCategoryRules.isSame`), so typing
/// "facial" when "Facial" exists chooses "Facial" instead of adding a twin. Pure.
enum ServiceCategoryChoice {
    /// The list after adding `raw` and the category the form takes: the new name at the end, or the existing one it
    /// matches. Nil for a name that is empty once cleaned.
    static func adding(_ raw: String, to categories: [String]) -> (categories: [String], chosen: String)? {
        let name = OnboardingRules.cleaned(raw)
        guard !name.isEmpty else { return nil }
        if let existing = chosen(name, among: categories) { return (categories, existing) }
        return (categories + [name], name)
    }

    /// The row of `categories` that `current` names, ignoring case and accents; nil when it names none of them.
    static func chosen(_ current: String, among categories: [String]) -> String? {
        categories.first { ServiceCategoryRules.isSame($0, current) }
    }

    /// The list after `category` became `newName`: the new name in its place, once (a rename onto another of her
    /// categories leaves one row of the two).
    static func renaming(_ category: String, to newName: String, in categories: [String]) -> [String] {
        var seen: Set<String> = []
        return categories.map { ServiceCategoryRules.isSame($0, category) ? newName : $0 }
            .filter { seen.insert(ServiceCategoryRules.key($0)).inserted }
    }

    /// The list without `category`.
    static func removing(_ category: String, from categories: [String]) -> [String] {
        categories.filter { !ServiceCategoryRules.isSame($0, category) }
    }

    /// The form's category after `category` became `replacement` (a new name, or "" once deleted): the
    /// replacement when the form was in it, the form's own otherwise.
    static func current(_ current: String, after category: String, becomes replacement: String) -> String {
        ServiceCategoryRules.isSame(current, category) ? replacement : current
    }
}
