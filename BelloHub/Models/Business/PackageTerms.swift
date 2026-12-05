//
//  PackageTerms.swift
//  BelloHub
//

import Foundation

/// What a package is (D184): a number of sessions of one service, one every `intervalWeeks`. Its price and how the
/// price shows are the package entry's own `priceAmount` and `priceDisplay`. Information only: nothing is charged and
/// no balance of paid sessions is kept. Booking the first session gives the client a `SessionPlan`.
struct PackageTerms: Hashable, Codable, Sendable {
    /// The service each session is (`Service.id` of a plain service).
    var serviceID: UUID
    var sessions: Int
    var intervalWeeks: Int

    /// The server accepts these (firebase/functions/src/contracts/profile.ts).
    static let sessionsRange = 2...50
    static let intervalWeeksRange = 1...52
}
