//
//  OnboardingCategoryBlocks.swift
//  BelloHub
//

/// How the Services step groups a profession's suggestions (services plan §7): by their ready-made category, in the
/// profession's order of categories, each service in the country's order inside its category. A category with no
/// suggestion is not shown, so it is never created. Like the Services list (two categories or fewer show open, one has
/// no title), a profession whose suggestions fall in one category shows them with no category heading. Pure.
enum OnboardingCategoryBlocks {
    static func blocks(
        _ rows: [OnboardingServiceRow], categories: [ServiceCategorySuggestion]
    ) -> [OnboardingServiceCategory] {
        let order = categories.map(\.key)
        // The catalog already put every suggestion in one of the profession's categories (`ServiceCatalog`).
        let byKey = Dictionary(grouping: rows) { $0.suggestion?.categoryKey ?? "" }
        let keys = order.filter { byKey[$0] != nil } + byKey.keys.filter { !order.contains($0) }.sorted()
        let showsTitles = keys.count > 1
        return keys.map { key in
            let name = categories.first { $0.key == key }?.name
            return OnboardingServiceCategory(
                key: key, title: showsTitles ? name : nil, rows: byKey[key] ?? []
            )
        }
    }
}
