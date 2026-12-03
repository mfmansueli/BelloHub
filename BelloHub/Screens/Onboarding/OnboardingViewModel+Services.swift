//
//  OnboardingViewModel+Services.swift
//  BelloHub
//

import Foundation

/// The Services step: the six suggestions of each profession in her country, and the services she creates.
extension OnboardingViewModel {
    var serviceList: OnboardingServiceList { catalog.list(for: draft) }

    /// Called when the list is on screen: says once that another country's suggestions took the place of the ones she
    /// saw. When some of her picks are not suggested there, the notice on the step says it instead, with their names.
    /// A price that went with the old currency is always said, also when she came back to the first country.
    func servicesShown() {
        let seen = draft.servicesRegionCode
        let lostPrices = draft.clearedPrices ?? false
        guard seen != draft.regionCode || lostPrices else { return }
        updateDraft {
            $0.servicesRegionCode = $0.regionCode
            $0.clearedPrices = nil
        }
        if lostPrices {
            toasts?.show(.suggestionsUpdatedWithoutPrices)
        } else if seen != nil, draft.droppedServiceNames == nil {
            toasts?.show(.suggestionsUpdated)
        }
    }

    func toggleService(_ row: OnboardingServiceRow) {
        updateDraft { $0.toggle(row) }
    }

    /// What is wrong with a service in the sheet; `row` is the one being edited.
    func issues(in service: DraftService, editing row: OnboardingServiceRow? = nil) -> [ServiceDraftIssue] {
        OnboardingRules.issues(in: service, among: serviceList.names(besides: row?.source))
    }

    /// Adds a service she typed, on top of the list. Returns false (and adds nothing) when its values are not valid;
    /// the sheet stays open with a problem toast over it (E09: a refused service used to vanish).
    @discardableResult
    func addCustomService(_ service: DraftService) -> Bool {
        guard issues(in: service).isEmpty else {
            toasts?.show(.serviceNotAdded)
            return false
        }
        updateDraft { $0.customServices.insert(service, at: 0) }
        return true
    }

    /// Stores what she changed in a row: false keeps the sheet open, as for a new one.
    @discardableResult
    func saveService(_ service: DraftService, for row: OnboardingServiceRow) -> Bool {
        guard issues(in: service, editing: row).isEmpty else {
            toasts?.show(.serviceNotAdded)
            return false
        }
        updateDraft { $0.store(service, for: row) }
        return true
    }

    /// Removes one of her services (E10). No question first: the toast's Undo puts it back where it was.
    func removeService(_ row: OnboardingServiceRow) {
        let before = draft
        updateDraft { $0.remove(row) }
        guard draft != before else { return }
        toasts?.show(.serviceRemoved, action: ToastAction(.undo) { [weak self] in
            self?.updateDraft { $0.restore(row, from: before) }
            self?.toasts?.announce(OnboardingFeedback.putBack.text)
        })
    }
}
