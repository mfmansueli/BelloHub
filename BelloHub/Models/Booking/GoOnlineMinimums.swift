//
//  GoOnlineMinimums.swift
//  BelloHub
//

import Foundation

/// What her booking page must have before it first goes online (D215, the owner's minimums of 2026-12-07): a page a
/// client can actually book and find. Pure and the one owner of the rule: the "Before going online" list on Booking
/// page, the Go online buttons, the Home offer and the publisher's own check (`PublishPayloads.blocker`) all ask it.
/// Go online never renames or disables (D261): with an item missing it validates in place, like a form's submit, and
/// Booking page scrolls to the list and lights the missing rows instead of publishing or opening another screen. A page
/// already online is never taken offline by it: a live page that misses an item only gets one line with the reason.
///
/// Required, in this order:
/// 1. `name`: her name or her business name.
/// 2. `link`: her link, claimed.
/// 3. `services`: one switched-on service with a duration and the value its price mode needs (D256, D257).
/// 4. `hours`: at least one bookable day in her week.
/// 5. `place`: where she sees clients, chosen (her place, at the client's home, or both), with the address for her
///    place, or the area she covers for home visits.
/// Optional: her photo, the policies (they keep their defaults) and the forms.
enum GoOnlineMinimums {
    /// Why the services item is missing.
    enum ServicesGap: Hashable, Sendable {
        case noServices
        /// Every service is switched off.
        case allOff
        /// The switched-on services wait for a value (D256).
        case noValue
        /// The switched-on services have no length (not reachable from the editor; kept so the reason is never wrong).
        case noTime
    }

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

    /// Switched-on services a client can book: listed on her page (`ServiceValue`: a value when its mode shows one,
    /// none needed for "on request" or "don't show", D256/D257) and with a length to book.
    static func bookable(_ services: [Service]) -> [Service] {
        services.filter { ServiceValue.isListed($0) && hasDuration($0) }
    }

    /// A length to book: its own, or its shortest option's (D183), as the page lists it.
    static func hasDuration(_ service: Service) -> Bool {
        ServiceOptionRules.shortestMinutes(service) > 0
    }

    /// Why no service can be booked yet, for the "Before going online" row; nil when one can.
    static func servicesGap(_ services: [Service]) -> ServicesGap? {
        guard bookable(services).isEmpty else { return nil }
        let active = services.filter(\.isActive)
        if services.isEmpty { return .noServices }
        if active.isEmpty { return .allOff }
        return active.contains(where: ServiceValue.isMissing) ? .noValue : .noTime
    }

    /// At least one day of her week has working time.
    static func hasBookableDay(_ availability: AvailabilitySettings) -> Bool {
        availability.weekly.contains { $0.endMinutes > $0.startMinutes }
    }
}
