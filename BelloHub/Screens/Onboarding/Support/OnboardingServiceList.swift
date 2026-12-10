//
//  OnboardingServiceList.swift
//  BelloHub
//

/// What the Services step lists: her own services and the edited suggestions that left her lists on top, then the
/// suggestions of each profession in its ready-made categories (`OnboardingCategoryBlocks`). One owner, so the screen,
/// Ready's count and the saved services always agree.
struct OnboardingServiceList: Equatable, Sendable {
    let groups: [OnboardingServiceGroup]

    init(draft: OnboardingDraft, menu: ServiceMenu, services: ServiceCatalog) {
        let own = draft.customServices.map { service in
            OnboardingServiceRow(
                source: .own(service.id), service: service, suggestion: nil,
                isChosen: !draft.switchedOffServices.contains(service.id)
            )
        }
        let offered = Set(menu.services.map(\.key))
        let kept = draft.edits.filter { !offered.contains($0.key) }.sorted { $0.key < $1.key }.map { key, edit in
            var service = edit.service
            if !edit.keepsName, let name = services.name(of: key, region: draft.regionCode) { service.name = name }
            return OnboardingServiceRow(
                source: .kept(key), service: service, suggestion: nil,
                isChosen: draft.selectedServiceKeys.contains(key)
            )
        }
        let showsTitles = menu.sections.count > 1
        let suggested = menu.sections.map { section in
            let rows = section.services.map { suggestion in
                OnboardingServiceRow(
                    source: .suggestion(suggestion.key), service: draft.values(of: suggestion),
                    suggestion: suggestion, isChosen: draft.selectedServiceKeys.contains(suggestion.key)
                )
            }
            return OnboardingServiceGroup(
                profession: section.profession, title: showsTitles ? section.title : nil,
                categories: OnboardingCategoryBlocks.blocks(rows, categories: section.categories)
            )
        }
        let hers = own + kept
        let hersGroup = OnboardingServiceGroup(
            profession: nil, title: nil, categories: [OnboardingServiceCategory(key: "", title: nil, rows: hers)]
        )
        groups = (hers.isEmpty ? [] : [hersGroup]) + suggested
    }

    var rows: [OnboardingServiceRow] { groups.flatMap(\.rows) }

    func row(_ source: OnboardingServiceRow.Source) -> OnboardingServiceRow? {
        rows.first { $0.source == source }
    }

    /// The services the workspace starts with, in their saved order: the order on screen.
    var chosen: [OnboardingServiceRow] { rows.filter(\.isChosen) }

    /// The categories the sheet's category list offers (canvas O3): those of every row on the list, her own services'
    /// and the suggestions', in the order on screen, then `current` when it is none of them. Cleaned, without empty
    /// ones, and each once ignoring case and accents, as the service editor's list (`ServiceRules.categories`).
    func categories(including current: String = "") -> [String] {
        var seen: Set<String> = []
        return (rows.map(\.service.category) + [current])
            .map(OnboardingRules.cleaned)
            .filter { !$0.isEmpty && seen.insert(OnboardingRules.comparisonKey($0)).inserted }
    }

    /// The names the other rows use, for the sheet's "is this name taken?".
    func names(besides source: OnboardingServiceRow.Source?) -> [String] {
        rows.filter { $0.source != source }.map(\.service.name)
    }
}
