//
//  AddOnLine.swift
//  BelloHub
//

import Foundation

/// How one add-on reads on her page and in her list (canvas L12, A1): "Henna · +15 min · +$25 · with Brows", or
/// "… · with every service". The Add-ons block's rows and the form's "On your page" line both say it with these words,
/// so they never differ. The names come from `AddOnRules.showsWithNames`.
enum AddOnLine {
    /// In the formatters' language.
    static func words(
        name: String, minutes: Int, price: Decimal?, showsWith names: [String], formatters: Formatters
    ) -> String {
        let parts = details(minutes: minutes, price: price, showsWith: names, formatters: formatters)
        return ([name].filter { !$0.isEmpty } + parts).joined(separator: " · ")
    }

    /// "+15 min", "+$25" (when it has a price) and "with Brows".
    static func details(minutes: Int, price: Decimal?, showsWith names: [String], formatters: Formatters) -> [String] {
        let locale = formatters.locale
        let time = LocalizedStringResource("addOns.row.extra", defaultValue: "+\(formatters.minutes(minutes))")
            .resolved(in: locale)
        let money = price.map { amount in
            LocalizedStringResource("addOns.row.extra", defaultValue: "+\(formatters.money(amount))")
                .resolved(in: locale)
        }
        let with = names.isEmpty
            ? LocalizedStringResource("addOns.row.withEvery").resolved(in: locale)
            : LocalizedStringResource(
                "addOns.row.with", defaultValue: "with \(names.formatted(.list(type: .and).locale(locale)))"
            ).resolved(in: locale)
        return [time, money, with].compactMap { $0 }
    }
}
