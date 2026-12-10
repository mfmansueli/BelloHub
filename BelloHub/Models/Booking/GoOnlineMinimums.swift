//
//  GoOnlineMinimums.swift
//  BelloHub
//

import Foundation

/// What her booking page must have before it first goes online (D215, the owner's minimums of 2026-12-07): a page a
/// client can actually book and find. Pure and the one owner of the rule: the "Before going online" list on Booking
/// page, the Go online buttons (which open the first missing item instead of publishing), the Home offer and the
/// publisher's own check (`PublishPayloads.blocker`) all ask it. A page already online is never taken offline by it:
/// a live page that misses an item only gets a gentle line asking to complete it.
///
/// Required, in the order Go online opens them:
/// 1. `name`: her name or her business name.
/// 2. `link`: her link, claimed.
/// 3. `services`: one switched-on service with a duration and a price (or "price on request").
/// 4. `hours`: at least one bookable day in her week.
/// 5. `place`: where she sees clients, chosen (her place, at the client's home, or both), with the address for her
///    place, or the area she covers for home visits.
/// Optional: her photo, the policies (they keep their defaults) and the forms.
enum GoOnlineMinimums {
    enum Item: String, CaseIterable, Sendable {
        case name
        case link
        case services
        case hours
        case place
    }

    static func missing(
        hasName: Bool, setup: BookingSetup, services: [Service], availability: AvailabilitySettings?
    ) -> [Item] {
        Item.allCases.filter { item in
            switch item {
            case .name: !hasName
            case .link: BookingReadiness.linkState(slug: setup.slug, check: .available) != .done
            case .services: bookable(services).isEmpty
            case .hours: !(availability.map(hasBookableDay) ?? false)
            case .place: BookingReadiness.placeState(setup) != .done
            }
        }
    }

    static func missing(_ inputs: PublishInputs) -> [Item] {
        missing(
            hasName: hasName(displayName: inputs.profile.displayName, businessName: inputs.profile.businessName),
            setup: inputs.setup, services: inputs.services, availability: inputs.availability
        )
    }

    static func hasName(displayName: String, businessName: String) -> Bool {
        ![displayName, businessName].allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    /// Switched-on services a client can book: a duration, and a price or "price on request".
    static func bookable(_ services: [Service]) -> [Service] {
        services.filter { $0.isActive && hasDuration($0) && hasPrice($0) }
    }

    /// A length to book: its own, or its shortest option's (D183), as the page lists it.
    static func hasDuration(_ service: Service) -> Bool {
        ServiceOptionRules.shortestMinutes(service) > 0
    }

    /// A price the page can show, or "price on request". With options the price is the options' (the page shows
    /// "from" the lowest), so the service's own amount does not count there: a service set up with one price and
    /// options without prices would go online with no price at all.
    static func hasPrice(_ service: Service) -> Bool {
        service.priceDisplay == .onRequest || ServiceOptionRules.fromPrice(service) != nil
    }

    /// At least one day of her week has working time.
    static func hasBookableDay(_ availability: AvailabilitySettings) -> Bool {
        availability.weekly.contains { $0.endMinutes > $0.startMinutes }
    }
}
