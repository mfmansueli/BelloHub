//
//  IncomingBookingPackage.swift
//  BelloHub
//

import Foundation

/// D184: a booking of a package's first session carries the package's terms as the server kept them, so the app can
/// give the client her treatment plan.
struct IncomingBookingPackage: Hashable, Codable, Sendable {
    /// The service each session is, as the server keeps ids (lower-case).
    let serviceId: String
    let sessions: Int
    let intervalWeeks: Int
}
