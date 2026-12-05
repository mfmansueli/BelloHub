//
//  ServiceMenu.swift
//  BelloHub
//

/// The services suggested for a set of professions in one country: a section per profession, in the order she chose
/// them, with the profession's ready-made categories. When two sections have a service of the same name (hair and
/// barber both cut hair), the one with a shared wording takes it, because two of her services never have the same name.
struct ServiceMenu: Equatable, Sendable {
    struct Section: Equatable, Sendable {
        let profession: ProfessionID
        let title: String
        let categories: [ServiceCategorySuggestion]
        let services: [SuggestedService]
    }

    let sections: [Section]

    init(professions: [ProfessionID], regionCode: String, catalog: SetupCatalog) {
        let plain = professions.compactMap { profession -> Section? in
            guard let entry = catalog.professions.entry(for: profession) else { return nil }
            let services = catalog.services.services(
                for: profession, region: regionCode, categories: entry.categories
            )
            return Section(
                profession: profession, title: entry.name, categories: entry.categories, services: services
            )
        }
        let uses = Dictionary(grouping: plain.flatMap(\.services), by: { OnboardingRules.comparisonKey($0.name) })
        sections = plain.map { section in
            Section(
                profession: section.profession, title: section.title, categories: section.categories,
                services: section.services.map { service in
                    guard (uses[OnboardingRules.comparisonKey(service.name)]?.count ?? 0) > 1,
                          let shared = catalog.services.sharedName(of: service.key) else { return service }
                    return service.named(shared)
                }
            )
        }
    }

    var services: [SuggestedService] { sections.flatMap(\.services) }

    func service(_ key: String) -> SuggestedService? {
        services.first { $0.key == key }
    }

    /// A profession's services, leaving out the ones she already has under the same name.
    func keys(of profession: ProfessionID, besides names: [String] = []) -> Set<String> {
        Set(services(of: profession, besides: names).map(\.key))
    }

    /// What starts chosen for a profession, leaving out the ones she already has under the same name.
    func preselected(for profession: ProfessionID, besides names: [String] = []) -> Set<String> {
        Set(services(of: profession, besides: names).filter(\.selected).map(\.key))
    }

    private func services(of profession: ProfessionID, besides names: [String]) -> [SuggestedService] {
        let taken = Set(names.map(OnboardingRules.comparisonKey))
        let services = sections.first { $0.profession == profession }?.services ?? []
        return services.filter { !taken.contains(OnboardingRules.comparisonKey($0.name)) }
    }
}
