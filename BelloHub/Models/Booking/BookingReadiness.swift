//
//  BookingReadiness.swift
//  BelloHub
//

import Foundation

/// What her booking page needs, item by item, for the readiness checklist that the setup's Ready step and Booking page
/// share (D115). Pure: the screens only draw what it says. Going online itself is still decided by
/// `PublishPayloads.firstPublishBlocker` (a link and a service); this agrees with it, item by item.
struct BookingReadiness: Equatable, Sendable {
    enum Item: String, Sendable {
        case link
        /// Where she sees clients: her address, the area she covers, or both, by her mode.
        case place
        case services
        case hours
        case whatsApp
    }

    enum State: Equatable, Sendable {
        case done
        /// Set as a suggestion only (the starter hours): she should look at it.
        case attention
        /// Required and not set.
        case missing
        /// Optional and not set.
        case open
    }

    struct Entry: Equatable, Sendable {
        let item: Item
        let state: State
    }

    /// What the app knows about a link that is not saved yet (the setup's suggestion).
    enum LinkCheck: Equatable, Sendable {
        case unknown
        case checking
        case available
        case taken
    }

    let entries: [Entry]

    func state(of item: Item) -> State? {
        entries.first { $0.item == item }?.state
    }

    /// Nothing required is missing: the link and a service are there.
    var canGoOnline: Bool {
        !entries.contains { $0.state == .missing }
    }

    /// `includesWhatsApp`: the setup's Ready step lists the number too; Booking page has its own section for it.
    static func evaluate(
        slug: String?, linkCheck: LinkCheck = .unknown, setup: BookingSetup, activeServices: Int,
        hoursAreStarter: Bool, whatsAppShown: Bool? = nil
    ) -> BookingReadiness {
        var entries = [
            Entry(item: .link, state: linkState(slug: slug, check: linkCheck)),
            Entry(item: .place, state: placeState(setup)),
            Entry(item: .services, state: activeServices > 0 ? .done : .missing),
            Entry(item: .hours, state: hoursAreStarter ? .attention : .done)
        ]
        if let whatsAppShown { entries.append(Entry(item: .whatsApp, state: whatsAppShown ? .done : .open)) }
        return BookingReadiness(entries: entries)
    }

    static func linkState(slug: String?, check: LinkCheck) -> State {
        guard let slug, !slug.isEmpty, BookingSlug.validate(slug) == nil else { return .missing }
        return check == .taken ? .missing : .done
    }

    /// Mode-aware: an address for her place, an area for home visits, either for both. Never required (D-D).
    static func placeState(_ setup: BookingSetup) -> State {
        let hasAddress = setup.location.map(BusinessLocationFormat.isComplete) ?? false
        let hasArea = !(setup.serviceArea ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let done = switch setup.resolvedWorkplaceMode {
        case .studio: hasAddress
        case .clientHomes: hasArea
        case .both: hasAddress || hasArea
        }
        return done ? .done : .open
    }
}
