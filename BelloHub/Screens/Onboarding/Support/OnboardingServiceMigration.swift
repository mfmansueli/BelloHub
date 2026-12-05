//
//  OnboardingServiceMigration.swift
//  BelloHub
//

/// Reads the services of a setup started before the list of services (one first service, with her duration and price,
/// and optional extras). Everything she chose or typed is kept; picks she never saw become today's suggestions.
enum OnboardingServiceMigration {
    static func migrated(
        _ draft: OnboardingDraft, step: OnboardingStep, catalog: SetupCatalog
    ) -> OnboardingDraft {
        guard draft.serviceEdits == nil else { return draft }
        var changed = draft
        changed.serviceEdits = [:]
        changed.serviceMinutes = [:]
        changed.servicePrices = [:]
        if sawServices(draft, step: step) {
            changed.firstServiceKey = draft.firstServiceKey.map { todaysKey($0, in: draft, catalog: catalog) }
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

    // MARK: - Private

    /// Whether she had been on the services step. The profession step chose one first service by itself, so two or more
    /// are picks of hers, even when she had gone back to an earlier step.
    private static func sawServices(_ draft: OnboardingDraft, step: OnboardingStep) -> Bool {
        step.rawValue >= OnboardingStep.services.rawValue || !draft.customServices.isEmpty
            || !draft.serviceMinutes.isEmpty || !draft.servicePrices.isEmpty
            || (draft.firstServiceKey != nil && draft.selectedServiceKeys.count > 1)
    }

    /// The key a service she had goes on under: today's, or its own when her country does not offer today's or she had
    /// chosen both (then they stay two services).
    private static func todaysKey(_ earlier: String, in draft: OnboardingDraft, catalog: SetupCatalog) -> String {
        let key = catalog.services.currentKey(earlier)
        guard key != earlier else { return earlier }
        let takesOver = catalog.menu(for: draft).service(key) != nil && !draft.selectedServiceKeys.contains(key)
        return takesOver ? key : earlier
    }

    private static func carryPicks(
        of draft: OnboardingDraft, into changed: inout OnboardingDraft, catalog: SetupCatalog
    ) {
        let menu = catalog.menu(for: draft)
        let chosen = draft.selectedServiceKeys
        changed.selectedServiceKeys = []
        for earlier in chosen.union(draft.serviceMinutes.keys).union(draft.servicePrices.keys).sorted() {
            guard let profession = catalog.services.profession(of: earlier), draft.professions.contains(profession),
                  let categories = catalog.professions.entry(for: profession)?.categories else { continue }
            let key = todaysKey(earlier, in: draft, catalog: catalog)
            let offered = menu.service(key)
            let source = offered
                ?? catalog.services.earlierService(key, region: draft.regionCode, categories: categories)
            guard let source, offered != nil || chosen.contains(earlier) else { continue }
            var service = DraftService(source)
            // The time beside a service she had chosen is the one she agreed to, whatever her country suggests now.
            if chosen.contains(earlier), let seen = catalog.services.earlierMinutes(of: earlier) {
                service.minutes = seen
            }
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
