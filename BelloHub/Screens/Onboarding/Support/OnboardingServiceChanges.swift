//
//  OnboardingServiceChanges.swift
//  BelloHub
//

/// How her services follow when she changes her professions or her country. What she created or edited is hers and
/// stays; untouched suggestions follow the new list.
enum OnboardingServiceChanges {
    /// The draft with a profession switched on or off. On: its preselected services join what she chose. Off: its
    /// untouched picks go with it, and a suggestion she edited and chose stays as her own service.
    static func toggling(
        _ profession: ProfessionID, in draft: OnboardingDraft, catalog: SetupCatalog
    ) -> OnboardingDraft {
        var changed = draft
        if let index = changed.professions.firstIndex(of: profession) {
            let keys = catalog.menu(for: draft).keys(of: profession)
            changed.professions.remove(at: index)
            changed.selectedServiceKeys.subtract(keys.subtracting(draft.edits.keys))
            changed.edits = changed.edits.filter { key, _ in
                !keys.contains(key) || draft.selectedServiceKeys.contains(key)
            }
            changed.droppedPicks = remaining((draft.droppedPicks ?? []).filter {
                catalog.services.profession(of: $0.key) != profession
            })
        } else {
            changed.professions.append(profession)
            let hers = hersNames(in: changed, catalog: catalog)
            let added = catalog.menu(for: changed).preselected(for: profession, besides: hers)
            changed.selectedServiceKeys.formUnion(added.subtracting(draft.edits.keys))
        }
        return changed
    }

    /// The draft moved to another country. Her own and edited services keep their name and time; their prices go only
    /// when the currency changes (a price in one currency is not a price in the other). Untouched suggestions become
    /// the new country's; picks she made stay while the country suggests them, and the rest are remembered: named on
    /// the Services step, and chosen again in a country that has them (a country tapped by mistake loses nothing).
    static func changingRegion(
        in draft: OnboardingDraft, to preset: RegionPreset, deviceTimeZoneID: String, catalog: SetupCatalog
    ) -> OnboardingDraft {
        let old = catalog.menu(for: draft)
        var changed = draft
        changed.edits = pinned(in: draft, catalog: catalog)
        changed.changeRegion(to: preset, deviceTimeZoneID: deviceTimeZoneID)
        if changed.currencyCode != draft.currencyCode {
            let hers = changed.customServices + changed.edits.values.map(\.service)
            if hers.contains(where: { $0.priceAmount != nil }) { changed.clearedPrices = true }
            changed.customServices = changed.customServices.map(withoutPrice)
            changed.edits = changed.edits.mapValues { edit in
                SuggestionEdit(
                    service: withoutPrice(edit.service), keepsName: edit.keepsName, keepsCategory: edit.keepsCategory
                )
            }
        }
        let new = catalog.menu(for: changed)
        let chosenEdits = Set(draft.edits.keys).intersection(draft.selectedServiceKeys)
        changed.edits = changed.edits.filter { key, edit in
            // Without its price, or in a country with her minutes, it may be the suggestion again. One that was already
            // hers stays even while it is off, as her own services do.
            guard let suggestion = new.service(key) else { return chosenEdits.contains(key) || old.service(key) == nil }
            return !edit.service.hasSameValues(as: DraftService(suggestion))
        }
        let picks = picks(in: draft, changed: changed, old: old, new: new, catalog: catalog)
        changed.selectedServiceKeys = picks.keys.union(chosenEdits)
        changed.droppedPicks = remaining(picks.dropped)
        return changed
    }

    // MARK: - Private

    /// Her picks among the untouched suggestions, after the country changed.
    private static func picks(
        in draft: OnboardingDraft, changed: OnboardingDraft, old: ServiceMenu, new: ServiceMenu, catalog: SetupCatalog
    ) -> (keys: Set<String>, dropped: [DroppedPick]) {
        let edited = Set(draft.edits.keys)
        let oldHers = hersNames(in: draft, catalog: catalog)
        let hers = hersNames(in: changed, catalog: catalog)
        var keys: Set<String> = []
        var dropped: [DroppedPick] = []
        for profession in draft.professions {
            let picked = draft.selectedServiceKeys.intersection(old.keys(of: profession)).subtracting(edited)
            let fresh = new.preselected(for: profession, besides: hers).subtracting(edited)
            let missed = (draft.droppedPicks ?? []).filter { catalog.services.profession(of: $0.key) == profession }
            let untouched = [[], oldHers].map { old.preselected(for: profession, besides: $0).subtracting(edited) }
            let isUntouched = untouched.contains(picked)
            if missed.isEmpty, isUntouched {
                keys.formUnion(fresh)
                continue
            }
            let kept = picked.intersection(new.keys(of: profession))
            let back = new.keys(of: profession, besides: hers).intersection(missed.map(\.key)).subtracting(edited)
            dropped += missed.filter { new.service($0.key) == nil }
            // What the last country had chosen by itself was no pick of hers.
            if !isUntouched {
                dropped += old.services.filter { picked.subtracting(kept).contains($0.key) }
                    .map { DroppedPick(key: $0.key, name: $0.name) }
            }
            let nothingLeft = kept.isEmpty && back.isEmpty && !picked.isEmpty
                && edited.intersection(draft.selectedServiceKeys).isDisjoint(with: old.keys(of: profession))
            keys.formUnion(nothingLeft ? fresh : kept.union(back))
        }
        return (keys, dropped)
    }

    private static func remaining(_ picks: [DroppedPick]) -> [DroppedPick]? {
        picks.isEmpty ? nil : picks
    }

    /// Her edits with the words she has seen: another country may call the same service something else.
    private static func pinned(in draft: OnboardingDraft, catalog: SetupCatalog) -> [String: SuggestionEdit] {
        let rows = catalog.list(for: draft).rows
        return draft.edits.reduce(into: [:]) { result, item in
            let shown = rows.first { $0.key == item.key }?.service ?? item.value.service
            result[item.key] = SuggestionEdit(service: shown, keepsName: true, keepsCategory: true)
        }
    }

    private static func hersNames(in draft: OnboardingDraft, catalog: SetupCatalog) -> [String] {
        catalog.list(for: draft).rows.filter(\.isHers).map(\.service.name)
    }

    private static func withoutPrice(_ service: DraftService) -> DraftService {
        var changed = service
        changed.priceAmount = nil
        return changed
    }
}
