//
//  ClientFormViewModel+Issues.swift
//  BelloHub
//

/// What to say next to each field. Nothing until she first tries to save. A phone problem goes away when she edits a
/// phone, until the next Save: a number is wrong until its last digit, so each key would be scolded.
extension ClientFormViewModel {
    var nameIssue: ClientFormRules.Issue? { shown.first { $0 == .nameMissing } }
    var phoneMissing: Bool { shownOfPhones.contains(.phoneMissing) }
    var phoneFailure: PhoneFailureReason? {
        shownOfPhones.lazy.compactMap { if case .phone(let failure) = $0 { failure } else { nil } }.first
    }
    var phoneMismatch: Bool { shownOfPhones.contains(.phoneMismatch) }
    var emailIssue: ClientFormRules.Issue? { shown.first { $0 == .emailInvalid } }
    var emailMismatch: Bool { shown.contains(.emailMismatch) }
    var birthdayProblem: BirthdayInput.Problem? {
        shown.lazy.compactMap { if case .birthday(let problem) = $0 { problem } else { nil } }.first
    }

    private var shown: [ClientFormRules.Issue] { showsValidation ? issues : [] }
    private var shownOfPhones: [ClientFormRules.Issue] {
        judgedPhones == [draft.phone, draft.confirmPhone] ? shown : []
    }
}
