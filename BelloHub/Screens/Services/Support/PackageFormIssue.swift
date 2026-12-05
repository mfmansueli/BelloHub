//
//  PackageFormIssue.swift
//  BelloHub
//

/// What keeps the New package form from saving (D184), in the order the form shows it.
enum PackageFormIssue: Equatable, Sendable {
    /// No service chosen yet, or the one chosen no longer exists.
    case noService
    /// She already has a package of this service with as many sessions.
    case duplicate
    case priceInvalid
}
