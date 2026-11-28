//
//  TimeZoneLabel.swift
//  BelloHub
//

import Foundation

/// How a time zone reads in the menu, all in her language: its name ("Horário Padrão de Brasília", "Ora dell’Europa
/// centrale"), and the city that tells it apart only when another zone on offer has the same name ("Hora da Europa
/// Ocidental · Lisboa" beside "· Madeira", "Australian Eastern Time · Sydney" beside "· Melbourne"). Name and city
/// both come from CLDR in the reader's language, the city through the exemplar location of `Date.FormatStyle` (as
/// `Formatters.zoneName` does), never from the identifier: the identifier's last part read "Sao Paulo" and "Rome" in
/// every language (SEG-1). Pure.
enum TimeZoneLabel {
    /// The label of `identifier` among the zones offered with it (the menu's options; it may include the zone).
    static func text(_ identifier: String, among offered: [String], locale: Locale) -> String {
        guard let name = name(identifier, locale: locale) else { return city(identifier, locale: locale) }
        let shared = offered.contains { $0 != identifier && Self.name($0, locale: locale) == name }
        return shared ? "\(name) · \(city(identifier, locale: locale))" : name
    }

    /// The zone's generic name in `locale` ("Central European Time", "Mitteleuropäische Zeit"), starting with a capital
    /// as a menu item does (CLDR writes "hora de Europa central" and "heure d’Europe centrale" for use inside a
    /// sentence). Nil for an unknown zone.
    static func name(_ identifier: String, locale: Locale) -> String? {
        guard let zone = TimeZone(identifier: identifier),
              let name = zone.localizedName(for: .generic, locale: locale), !name.isEmpty else { return nil }
        return name.prefix(1).uppercased(with: locale) + name.dropFirst()
    }

    /// The zone's city in `locale` ("Roma", "Rom", "روما"); a zone with no city (`Etc/GMT+3`) or an unknown one keeps
    /// the identifier's last part, because CLDR would answer "Unknown City".
    static func city(_ identifier: String, locale: Locale) -> String {
        let lastPart = identifier.split(separator: "/").last.map { $0.replacingOccurrences(of: "_", with: " ") }
            ?? identifier
        guard let zone = TimeZone(identifier: identifier), identifier.contains("/"), !identifier.hasPrefix("Etc/")
        else { return lastPart }
        let style = Date.FormatStyle(locale: locale, timeZone: zone).timeZone(.exemplarLocation)
        // The city does not change with the date; any instant names it.
        return Date(timeIntervalSinceReferenceDate: 0).formatted(style)
    }
}
