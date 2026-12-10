//
//  PriceCardRules.swift
//  BelloHub
//

import Foundation

/// The rules of the one price card (service, package, canvas E1-E7, P1, D256-D260): what the live line under the menu
/// says while she types or picks, when the value carries the "No price yet" chip, how the value's label reads, and
/// which ways of showing a service with options offers. Pure. Whether a mode needs a value belongs to `ServiceValue`;
/// what a shown price reads like belongs to `Pricing.label`: this type only asks them, so the card, the list and her
/// page never disagree.
enum PriceCardRules {
    /// What the live line under the card's menu says.
    enum Line: Equatable, Sendable {
        /// What her page shows: "Clients see: $60", "From $60", "Price on request" or "No price".
        case sees(PriceLabel)
        /// Something new with no value typed yet in a mode that shows one: the price appears once she types it.
        case appearsWhenTyped
        /// Saved with no value in a mode that shows one: it stays off her page until it has one (D256).
        case offUntilValue
    }

    /// The line for a value (`amount`, nil when none or not a number yet) shown as `display`. `hasOptions`: the
    /// value is the lowest option's, so the page reads "From" (D183). `isNew`: nothing saved yet, so no warning tone
    /// before she has started (E1).
    static func line(amount: Decimal?, display: PriceDisplay, hasOptions: Bool = false, isNew: Bool) -> Line {
        guard !ServiceValue.needsValue(display) || amount != nil else {
            return isNew ? .appearsWhenTyped : .offUntilValue
        }
        if hasOptions, ServiceValue.needsValue(display), let amount { return .sees(.startingFrom(amount)) }
        return .sees(Pricing.label(amount: amount, display: display))
    }

    /// The value carries the amber "No price yet" chip: saved, and its mode needs a value it has not got (E4).
    static func showsMissingChip(
        amount: Decimal?, display: PriceDisplay, hasOptions: Bool = false, isNew: Bool
    ) -> Bool {
        line(amount: amount, display: display, hasOptions: hasOptions, isNew: isNew) == .offUntilValue
    }

    /// "On request" and "Don't show" never send the value: the field is hers, and optional (E5, E6, E8).
    static func isJustForYou(_ display: PriceDisplay) -> Bool {
        !ServiceValue.needsValue(display)
    }

    /// The ways the menu offers: with options there is no single price to show, so "Show price" goes (E7).
    static func modes(_ offered: [PriceDisplay], hasOptions: Bool) -> [PriceDisplay] {
        hasOptions ? offered.filter { $0 != .show } : offered
    }

    /// The way the menu shows as chosen: with options "Show price" reads as what the page does with it, "From".
    static func shownMode(_ display: PriceDisplay, hasOptions: Bool) -> PriceDisplay {
        hasOptions && display == .show ? .startingFrom : display
    }
}
