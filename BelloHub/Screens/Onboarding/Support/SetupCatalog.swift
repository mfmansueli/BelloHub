//
//  SetupCatalog.swift
//  BelloHub
//

/// Everything the setup suggests: the professions with their tags and record fields, in the app's language, and the
/// services of her country.
struct SetupCatalog: Equatable, Sendable {
    let professions: ProfessionCatalog
    let services: ServiceCatalog

    /// The services suggested for the draft's professions in its country.
    func menu(for draft: OnboardingDraft) -> ServiceMenu {
        ServiceMenu(professions: draft.professions, regionCode: draft.regionCode, catalog: self)
    }

    /// What the Services step lists for the draft.
    func list(for draft: OnboardingDraft) -> OnboardingServiceList {
        OnboardingServiceList(draft: draft, menu: menu(for: draft), services: services)
    }
}
