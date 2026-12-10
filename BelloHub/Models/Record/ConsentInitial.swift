//
//  ConsentInitial.swift
//  BelloHub
//

import Foundation

/// One page of her document the client initialled by link (D227): the page, counted from 0, and when. Kept sealed in
/// the consent record with the signature (`ConsentRecord.initials`).
struct ConsentInitial: Hashable, Codable, Sendable {
    let page: Int
    let at: Date
}
