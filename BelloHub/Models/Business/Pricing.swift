//
//  Pricing.swift
//  BelloHub
//

import Foundation

/// Display-only price rules. There is no payment, deposit, invoice or revenue anywhere in the product.
enum Pricing {
    static func label(amount: Decimal?, display: PriceDisplay) -> PriceLabel {
        switch display {
        case .hide: .hidden
        case .onRequest: .onRequest
        case .show: amount.map(PriceLabel.exact) ?? .hidden
        case .startingFrom: amount.map(PriceLabel.startingFrom) ?? .onRequest
        }
    }
}
