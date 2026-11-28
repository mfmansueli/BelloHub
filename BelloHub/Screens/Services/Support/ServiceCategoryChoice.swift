//
//  ServiceCategoryChoice.swift
//  BelloHub
//

import Foundation

/// The service form's category list (D108): what "New category" does with the name she typed, and which row of the
/// list carries the check mark. A category is the same one ignoring case and accents, as `ServiceRules.categories`
/// reads them, so typing "facial" when "Facial" exists chooses "Facial" instead of adding a twin. Pure.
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
        let key = OnboardingRules.comparisonKey(OnboardingRules.cleaned(current))
        guard !key.isEmpty else { return nil }
        return categories.first { OnboardingRules.comparisonKey(OnboardingRules.cleaned($0)) == key }
    }
}
