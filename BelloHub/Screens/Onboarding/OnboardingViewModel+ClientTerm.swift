//
//  OnboardingViewModel+ClientTerm.swift
//  BelloHub
//

import Foundation

/// The word for the people she sees, offered on the profession step (forms plan 12.5). Her professions move it
/// (`toggle`, through `ClientTermSuggestion`) until she picks one here.
extension OnboardingViewModel {
    /// The word her professions suggest; nil when none does.
    var clientTermSuggestion: ClientTermSuggestion? {
        ClientTermSuggestion.make(for: draft.professions, in: catalog.professions)
    }

    var showsClientTerm: Bool { ClientTermSuggestion.showsLine(for: draft, in: catalog.professions) }

    /// She picked the word on the profession step; it stays, whatever professions she picks next.
    func setClientTerm(_ term: ClientTerm) {
        updateDraft {
            $0.clientTerm = term
            $0.clientTermChosen = true
        }
    }
}
