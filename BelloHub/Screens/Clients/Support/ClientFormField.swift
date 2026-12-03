//
//  ClientFormField.swift
//  BelloHub
//

/// The fields of the client forms that can hold a problem, in the order they stand on the screen.
enum ClientFormField: Hashable, CaseIterable, Sendable {
    case name
    case phone
    case confirmPhone
    case email
    case confirmEmail
    case birthday

    init(_ issue: ClientFormRules.Issue) {
        self = switch issue {
        case .nameMissing: .name
        case .phoneMissing, .phone: .phone
        case .phoneMismatch: .confirmPhone
        case .emailInvalid: .email
        case .emailMismatch: .confirmEmail
        case .birthday: .birthday
        }
    }
}
