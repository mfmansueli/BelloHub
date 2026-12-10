//
//  PriceDisplay+Label.swift
//  BelloHub
//

import Foundation

extension PriceDisplay {
    /// The choice as the price card's menu words it (D260): "Show price", "From", "On request", "Don't show".
    var label: LocalizedStringResource {
        switch self {
        case .show: "services.priceCard.mode.show"
        case .startingFrom: "services.priceCard.mode.startingFrom"
        case .onRequest: "services.priceCard.mode.onRequest"
        case .hide: "services.priceCard.mode.hide"
        }
    }
}
