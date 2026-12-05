//
//  ServiceKind.swift
//  BelloHub
//

/// What a catalog entry is (D184): a service, or a package of sessions of one service.
enum ServiceKind: String, PersistedEnum {
    case service
    case package

    /// A kind this version does not know reads as a plain service, so the entry stays usable.
    static let fallback = ServiceKind.service
}
