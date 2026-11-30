//
//  FormOptionValue.swift
//  BelloHub
//

import Foundation

/// What one answer adds to one indicator. Only values above zero are stored (`FormOption.setPoints`), so "0" and
/// "not set" are the same thing and two equal forms always compare equal.
struct FormOptionValue: Hashable, Codable, Sendable {
    let indicatorID: UUID
    let points: Int
}
