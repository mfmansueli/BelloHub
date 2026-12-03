//
//  VisitAddOns.swift
//  BelloHub
//

import Foundation

/// The add-ons of a visit in words, "With LED mask and brow tint", the same under its service everywhere. Nil when the
/// visit has none.
enum VisitAddOns {
    static func text(_ addOns: [String]?, formatters: Formatters, locale: Locale) -> String? {
        guard let addOns, !addOns.isEmpty else { return nil }
        let names = formatters.list(addOns.map(BidiIsolate.wrap))
        return LocalizedStringResource("visit.addOns", defaultValue: "With \(names)").resolved(in: locale)
    }
}
