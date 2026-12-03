//
//  OnboardingServiceList.swift
//  BelloHub
//

/// What the Services step lists: her own services and the edited suggestions that left her lists on top, then the six
/// suggestions of each profession. One owner, so the screen, Ready's count and the saved services always agree.
struct OnboardingServiceList: Equatable, Sendable {
    let groups: [OnboardingServiceGroup]
    private let firstKey: String?

    init(draft: OnboardingDraft, menu: ServiceMenu, services: ServiceCatalog) {
        firstKey = draft.firstServiceKey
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
            OnboardingServiceGroup(
                profession: section.profession, title: showsTitles ? section.title : nil,
                rows: section.services.map { suggestion in
                    OnboardingServiceRow(
                        source: .suggestion(suggestion.key), service: draft.values(of: suggestion),
                        suggestion: suggestion, isChosen: draft.selectedServiceKeys.contains(suggestion.key)
                    )
                }
            )
        }
        let hers = own + kept
        groups = (hers.isEmpty ? [] : [OnboardingServiceGroup(profession: nil, title: nil, rows: hers)]) + suggested
    }

    var rows: [OnboardingServiceRow] { groups.flatMap(\.rows) }

    func row(_ source: OnboardingServiceRow.Source) -> OnboardingServiceRow? {
        rows.first { $0.source == source }
    }

    /// The services the workspace starts with, in their saved order: the order on screen, except that a setup started
    /// before the list still has its first service first.
    var chosen: [OnboardingServiceRow] {
        let chosen = rows.filter(\.isChosen)
        guard let firstKey else { return chosen }
        return chosen.filter { $0.key == firstKey } + chosen.filter { $0.key != firstKey }
    }

    /// The names the other rows use, for the sheet's "is this name taken?".
    func names(besides source: OnboardingServiceRow.Source?) -> [String] {
        rows.filter { $0.source != source }.map(\.service.name)
    }
}
