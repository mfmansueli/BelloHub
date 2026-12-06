//
//  ClientTermSuggestion.swift
//  BelloHub
//

/// The word the setup suggests for the people she sees (forms plan 12.5): "patients" for aesthetic injectors and foot
/// care, from `clientTerm` in the profession catalog. The setup used to leave it on "clients" until she found
/// More, Language and region by herself; the profession step now offers it under the grid, and one tap changes it.
struct ClientTermSuggestion: Equatable, Sendable {
    let term: ClientTerm
    /// The profession it comes from, named under the row ("Suggested for aesthetic injectors").
    let profession: ProfessionID

    /// The first of her professions, in the order she chose them, whose catalog entry suggests a word; nil when none
    /// does.
    static func make(for professions: [ProfessionID], in catalog: ProfessionCatalog) -> ClientTermSuggestion? {
        for profession in professions {
            if let term = catalog.entry(for: profession)?.clientTerm {
                return ClientTermSuggestion(term: term, profession: profession)
            }
        }
        return nil
    }

    /// The draft after her professions changed: the word follows the suggestion ("clients" with none) until she picks
    /// one herself, which then stays whatever she chooses next.
    static func following(_ draft: OnboardingDraft, in catalog: ProfessionCatalog) -> OnboardingDraft {
        guard draft.clientTermChosen != true else { return draft }
        var changed = draft
        changed.clientTerm = make(for: draft.professions, in: catalog)?.term ?? .client
        return changed
    }

    /// The profession step shows the line while a profession suggests a word, or once she chose one there; for
    /// everyone else "clients" is right and the line would be one more thing to read.
    static func showsLine(for draft: OnboardingDraft, in catalog: ProfessionCatalog) -> Bool {
        draft.clientTermChosen == true || make(for: draft.professions, in: catalog) != nil
    }
}
