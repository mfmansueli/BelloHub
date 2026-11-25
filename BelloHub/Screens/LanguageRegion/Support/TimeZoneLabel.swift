//
//  TimeZoneLabel.swift
//  BelloHub
//

import Foundation

/// How a time zone reads in the menu: its name in her language and the city that identifies it ("Brasilia Time ·
/// Sao Paulo"), because several zones of one country share a name ("Eastern Time" is New York and Detroit). Pure.
enum TimeZoneLabel {
    static func text(_ identifier: String, locale: Locale) -> String {
        let city = identifier.split(separator: "/").last.map { $0.replacingOccurrences(of: "_", with: " ") }
            ?? identifier
        guard let zone = TimeZone(identifier: identifier),
              let name = zone.localizedName(for: .generic, locale: locale), !name.isEmpty else { return city }
        return name == city ? name : "\(name) · \(city)"
    }
}
