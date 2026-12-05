//
//  ProductDose.swift
//  BelloHub
//

import Foundation

/// How much of a product was used (D163, R8). It lives inside the product's own words ("Serum, 2 ml"), so the saved
/// record does not change. A product whose name already ends like that is left alone when it is one of hers. Pure.
struct ProductDose: Equatable, Sendable {
    let name: String
    var amount: Decimal?
    /// As she sees it ("ml", "g", "drops").
    var unit: String?

    /// The item's name and amount. `known` are the names her list offers: an item that is one of them has no amount,
    /// and only then is the end of the words read as one.
    static func parse(_ item: String, known: [String]) -> ProductDose {
        if let same = OptionNameRules.match(item, in: known) { return ProductDose(name: same) }
        let pattern = #/^(?<name>.+), (?<amount>\d+(?:[.,]\d+)?) (?<unit>\S+)$/#
        guard let found = item.wholeMatch(of: pattern),
              let amount = Decimal(string: found.output.amount.replacingOccurrences(of: ",", with: "."),
                                   locale: Locale(identifier: "en_US_POSIX"))
        else { return ProductDose(name: item) }
        let name = String(found.output.name)
        return ProductDose(
            name: OptionNameRules.match(name, in: known) ?? name, amount: amount, unit: String(found.output.unit)
        )
    }

    /// The words the record keeps.
    func text(locale: Locale) -> String {
        guard let amount, amount > 0, let unit else { return name }
        return "\(name), \(Self.amountText(amount, locale: locale)) \(unit)"
    }

    /// Western digits in every language, so the words read back as the same amount.
    static func amountText(_ amount: Decimal, locale: Locale) -> String {
        let separator = locale.decimalSeparator == "," ? "," : "."
        return "\(amount)".replacingOccurrences(of: ".", with: separator)
    }

    /// One more: the first touch is 1, and half before it.
    var more: Decimal { amount.map { $0 < 1 ? 1 : $0 + 1 } ?? 1 }

    /// One less: 1, then a half, then no amount.
    var less: Decimal? {
        guard let amount, amount > Decimal(0.5) else { return nil }
        return amount <= 1 ? Decimal(0.5) : amount - 1
    }

    // MARK: - The whole answer

    /// The names of the chosen items, spelled as her list spells them.
    static func names(_ items: [String], known: [String]) -> [String] {
        items.map { parse($0, known: known).name }
    }

    /// The items with `dose` in place of the one with its name.
    static func replacing(_ dose: ProductDose, in items: [String], known: [String], locale: Locale) -> [String] {
        items.map { item in
            OptionNameRules.match(parse(item, known: known).name, in: [dose.name]) == nil
                ? item : dose.text(locale: locale)
        }
    }

    /// The items after a touch on a product: gone with its amount, or added with none.
    static func toggling(_ name: String, in items: [String], known: [String]) -> [String] {
        let kept = items.filter { OptionNameRules.match(parse($0, known: known).name, in: [name]) == nil }
        return kept.count == items.count ? items + [name] : kept
    }
}
