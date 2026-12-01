//
//  FormsServiceError.swift
//  BelloHub
//

/// What `FormsService` refuses before it reaches the vault.
enum FormsServiceError: Error, Equatable {
    /// Creating or editing her own forms needs Bello Hub Pro (D121).
    case needsPro
    /// The form cannot be saved as it is; the builder shows each issue where it belongs.
    case invalid([FormIssue])
    /// The vault is not open (locked or failed to open).
    case unavailable
}
