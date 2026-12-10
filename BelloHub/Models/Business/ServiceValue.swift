//
//  ServiceValue.swift
//  BelloHub
//

import Foundation

/// Whether a service has the value its price mode asks for (D256, canvas `servicos-editor-2026-12`). Pure, and the one
/// owner of "Sem valor": the list's chip, the editor's live line, Definir valores, the publisher and the go-online rule
/// all ask it.
///
/// - "Show" and "From" need a value: the service's own, or one option's (D183 keeps the value on the options). Without
///   one it still saves, carries the "Sem valor" chip and stays off her page until it has one, as a service switched
///   off does.
/// - "On request" and "Don't show" need none: a value typed there is hers only, never sent.
enum ServiceValue {
    /// The price mode asks for a value and the service has none.
    static func isMissing(_ service: Service) -> Bool {
        needsValue(service.priceDisplay) && ServiceOptionRules.fromPrice(service) == nil
    }

    /// One option without a value while the mode shows values: the editor marks it, and it shows with no price on
    /// the page (D258: an option without a value never blocks the service).
    static func isMissing(_ option: ServiceOption, display: PriceDisplay) -> Bool {
        needsValue(display) && option.priceAmount == nil
    }

    /// Switched on and with the value its mode needs: her page lists it.
    static func isListed(_ service: Service) -> Bool {
        service.isActive && !isMissing(service)
    }

    /// "Show" and "From" show a number; "On request" and "Don't show" do not.
    static func needsValue(_ display: PriceDisplay) -> Bool {
        display == .show || display == .startingFrom
    }

    /// The switched-on services still waiting for a value, in her order: what Definir valores lists.
    static func waiting(_ services: [Service]) -> [Service] {
        services.filter { $0.isActive && isMissing($0) }.sorted { ($0.position, $0.name) < ($1.position, $1.name) }
    }
}
