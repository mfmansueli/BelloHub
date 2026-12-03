//
//  ServiceDraftIssue.swift
//  BelloHub
//

/// Why a service of the setup cannot be saved yet.
enum ServiceDraftIssue: Equatable, Sendable {
    case nameMissing
    case nameTooLong
    case nameTaken
    case priceNegative
}
