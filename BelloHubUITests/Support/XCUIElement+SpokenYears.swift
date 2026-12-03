//
//  XCUIElement+SpokenYears.swift
//  BelloHubUITests
//

import XCTest

extension XCUIElement {
    /// How many dates with a year the element's words have ("Aug 12, 2026" is one), whatever the order of the date.
    @MainActor
    var spokenYears: Int {
        "\(label) \(value as? String ?? "")".matches(of: /\b20\d{2}\b/).count
    }
}
