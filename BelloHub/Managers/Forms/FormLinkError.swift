//
//  FormLinkError.swift
//  BelloHub
//

/// Why a form link could not be made, shared again or cancelled (D132).
enum FormLinkError: Error, Equatable, Sendable {
    /// Her own forms need Bello Hub Pro to send (D121); the health form never does.
    case needsPro
    /// The form version is not stored on this iPhone (or has no questions to send).
    case formUnavailable
    /// She has no health form published yet (Mais › Clientes › Ficha de saúde).
    case noHealthForm
    /// The vault could not be read.
    case vaultUnavailable
    /// The form breaks a cap of a published form (too many questions, a question too long…): sending again cannot
    /// help, she changes the form first (`CustomFormRules.saveIssues`; form import fidelity, C9).
    case needsChanges
    /// The server could not be reached or refused; the words come from `BookingSyncService.text(for:)`.
    case server(BookingRepositoryError)

    /// No answer came, or the server was busy: the link may exist there, so the same id is asked for again.
    var isWorthRetrying: Bool {
        guard case .server(let error) = self else { return false }
        return error == .unreachable || error == .busy
    }
}
