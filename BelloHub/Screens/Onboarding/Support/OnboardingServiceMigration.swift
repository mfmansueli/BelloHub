//
//  OnboardingServiceMigration.swift
//  BelloHub
//

/// Reads the services of a setup started before the list of services (one first service, with her duration and price, and
/// optional extras). Everything she chose or typed is kept; picks she never saw become today's suggestions.
enum OnboardingServiceMigration {
    static func migrated(
        _ draft: OnboardingDraft, step: OnboardingStep, catalog: SetupCatalog
    ) -> OnboardingDraft {
        guard draft.serviceEdits == nil else { return draft }
        var changed = draft
        changed.serviceEdits = [:]
        changed.serviceMinutes = [:]
        changed.servicePrices = [:]
        let sawServices = step.rawValue >= OnboardingStep.services.rawValue || !draft.customServices.isEmpty
            || !draft.serviceMinutes.isEmpty || !draft.servicePrices.isEmpty
        if sawServices {
            changed.firstServiceKey = draft.firstServiceKey.map(catalog.services.currentKey)
            carryPicks(of: draft, into: &changed, catalog: catalog)
        } else {
            changed.firstServiceKey = nil
            changed.selectedServiceKeys = []
        }
        if catalog.list(for: changed).chosen.isEmpty {
            let menu = catalog.menu(for: changed)
            for profession in changed.professions {
                changed.selectedServiceKeys.formUnion(menu.preselected(for: profession))
            }
        }
        return changed
    }

    private static func carryPicks(
        of draft: OnboardingDraft, into changed: inout OnboardingDraft, catalog: SetupCatalog
    ) {
        let menu = catalog.menu(for: draft)
        let chosen = draft.selectedServiceKeys
        changed.selectedServiceKeys = []
        for earlier in chosen.union(draft.serviceMinutes.keys).union(draft.servicePrices.keys).sorted() {
            let key = catalog.services.currentKey(earlier)
            guard let profession = catalog.services.profession(of: key), draft.professions.contains(profession),
                  let category = catalog.professions.entry(for: profession)?.serviceCategory else { continue }
            let offered = menu.service(key)
            let source = offered
                ?? catalog.services.earlierService(key, region: draft.regionCode, category: category)
            guard let source, offered != nil || chosen.contains(earlier) else { continue }
            var service = DraftService(source)
            if let minutes = draft.serviceMinutes[earlier] { service.minutes = minutes }
            service.priceAmount = draft.servicePrices[earlier]
            if chosen.contains(earlier) { changed.selectedServiceKeys.insert(key) }
            // A service no list has any more is hers now, with the words she saw.
            let isGone = offered == nil
            if isGone || !service.hasSameValues(as: DraftService(source)) {
                changed.edits[key] = SuggestionEdit(service: service, keepsName: isGone, keepsCategory: isGone)
            }
        }
    }
}
