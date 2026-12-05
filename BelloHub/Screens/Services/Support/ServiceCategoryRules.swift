//
//  ServiceCategoryRules.swift
//  BelloHub
//

import Foundation

/// Her service categories as a thing of their own (PICK-2). A category lives only on her services
/// (`Service.category`), so renaming one rewrites every service in it and deleting one leaves its services with no
/// category; the services themselves stay. Two names are the same category ignoring case, accents and extra spaces,
/// as `ServiceRules.categories` reads them. Pure: `ServicesViewModel` writes what these return.
enum ServiceCategoryRules {
    /// Whether `name` names `category`. An empty name names none.
    static func isSame(_ name: String, _ category: String) -> Bool {
        let wanted = key(category)
        return !wanted.isEmpty && key(name) == wanted
    }

    /// The form a category is compared by: cleaned, then without case or accents (one owner,
    /// `ServiceCategoryBlocks.key`).
    static func key(_ name: String) -> String {
        ServiceCategoryBlocks.key(name)
    }

    /// How many of `services` are in `category`.
    static func count(of category: String, among services: [Service]) -> Int {
        services.filter { isSame($0.category, category) }.count
    }

    /// The name `category` takes when she types `raw`: the spelling of another of `categories` it names (the two
    /// become one), or the cleaned name. A change of case or accents alone is a rename too. Nil when the name is empty
    /// or exactly the one it has.
    static func newName(renaming category: String, to raw: String, among categories: [String]) -> String? {
        let name = OnboardingRules.cleaned(raw)
        guard !name.isEmpty, name != OnboardingRules.cleaned(category) else { return nil }
        return categories.first { isSame(name, $0) && !isSame($0, category) } ?? name
    }

    /// The services in `category`, now in `newName`. The others are left out: there is nothing to write for them.
    static func renaming(_ category: String, to newName: String, among services: [Service]) -> [Service] {
        services.filter { isSame($0.category, category) }.map { service in
            var renamed = service
            renamed.category = newName
            return renamed
        }
    }

    /// The services in `category`, now with no category.
    static func clearing(_ category: String, among services: [Service]) -> [Service] {
        renaming(category, to: "", among: services)
    }
}
