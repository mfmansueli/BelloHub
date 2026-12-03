//
//  OnboardingDraft+Services.swift
//  BelloHub
//

import Foundation

/// The services of the draft: what she sees of a suggestion, and the changes of one row.
extension OnboardingDraft {
    var edits: [String: SuggestionEdit] {
        get { serviceEdits ?? [:] }
        set { serviceEdits = newValue }
    }

    var switchedOffServices: Set<UUID> {
        get { switchedOffOwnServices ?? [] }
        set { switchedOffOwnServices = newValue.isEmpty ? nil : newValue }
    }

    /// For the notice on the Services step.
    var droppedServiceNames: [String]? { droppedPicks?.map(\.name) }

    /// A suggestion as it would be saved: hers where she edited it, the suggestion's otherwise.
    func values(of suggestion: SuggestedService) -> DraftService {
        guard let edit = edits[suggestion.key] else { return DraftService(suggestion) }
        var service = edit.service
        if !edit.keepsName { service.name = suggestion.name }
        if !edit.keepsCategory { service.category = suggestion.category }
        return service
    }

    /// Switches a row on or off. Her own services and her edits stay in the list either way.
    mutating func toggle(_ row: OnboardingServiceRow) {
        switch row.source {
        case .own(let id):
            if row.isChosen { switchedOffServices.insert(id) } else { switchedOffServices.remove(id) }
        case .kept(let key), .suggestion(let key):
            if row.isChosen { selectedServiceKeys.remove(key) } else { selectedServiceKeys.insert(key) }
        }
    }

    /// Stores what the sheet returned for a row. Values equal to the suggestion's are no edit at all.
    mutating func store(_ service: DraftService, for row: OnboardingServiceRow) {
        var stored = service
        stored.name = OnboardingRules.cleaned(service.name)
        stored.category = OnboardingRules.cleaned(service.category)
        switch row.source {
        case .own(let id):
            guard let index = customServices.firstIndex(where: { $0.id == id }) else { return }
            customServices[index] = stored
        case .kept(let key):
            edits[key] = SuggestionEdit(service: stored, keepsName: true, keepsCategory: true)
        case .suggestion(let key):
            guard let suggestion = row.suggestion else { return }
            if stored.hasSameValues(as: DraftService(suggestion)) {
                edits[key] = nil
            } else {
                edits[key] = SuggestionEdit(
                    service: stored, keepsName: stored.name != suggestion.name,
                    keepsCategory: stored.category != suggestion.category
                )
            }
        }
    }

    /// Takes one of her rows out of the list. A suggestion is switched off instead, never removed.
    mutating func remove(_ row: OnboardingServiceRow) {
        switch row.source {
        case .own(let id):
            customServices.removeAll { $0.id == id }
            switchedOffServices.remove(id)
        case .kept(let key):
            edits[key] = nil
            selectedServiceKeys.remove(key)
        case .suggestion: break
        }
    }

    /// Puts back a row `remove` took out, at the place it had among hers.
    mutating func restore(_ row: OnboardingServiceRow, from before: OnboardingDraft) {
        switch row.source {
        case .own(let id):
            guard !customServices.contains(where: { $0.id == id }) else { return }
            let index = before.customServices.firstIndex { $0.id == id } ?? 0
            customServices.insert(row.service, at: min(index, customServices.count))
            if !row.isChosen { switchedOffServices.insert(id) }
        case .kept(let key):
            guard edits[key] == nil else { return }
            edits[key] = before.edits[key]
            if row.isChosen { selectedServiceKeys.insert(key) }
        case .suggestion: break
        }
    }
}
