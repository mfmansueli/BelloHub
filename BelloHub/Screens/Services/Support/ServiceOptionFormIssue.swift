//
//  ServiceOptionFormIssue.swift
//  BelloHub
//

/// What keeps the New option form from adding (D183), in the order the form shows it.
enum ServiceOptionFormIssue: Equatable, Sendable {
    case nameEmpty
    case nameTooLong
    /// Another option of this service has the name.
    case nameTaken
    case priceInvalid
}
