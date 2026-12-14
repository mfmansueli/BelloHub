//
//  BookingReadiness.swift
//  BelloHub
//

import Foundation

/// What her booking page needs, item by item, for the readiness checklist that the setup's Ready step and Booking page
/// share (D115). Pure: the screens only draw what it says. What is required is `GoOnlineMinimums`' rule (D215); this
/// says it item by item, with the starter hours to check and the optional WhatsApp number.
struct BookingReadiness: Equatable, Sendable {
    /// The same names as `GoOnlineMinimums.Item` where both exist, so a missing minimum finds its row.
    enum Item: String, Sendable {
        /// Her name or business name: always the first row, checked once set (MR-O3: "Your name" is on the list, like
        /// every other part of her page).
        case name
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
        /// Not met, but the next step rather than a failure: the setup's Ready step, where nothing blocks, says what
        /// comes before going online (O4: the prices). No chip and no check.
        case nextStep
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

    /// Nothing required in this list is missing.
    var canGoOnline: Bool {
        !entries.contains { $0.state == .missing }
    }

    /// `whatsAppShown`: the setup's Ready step lists the number too; Booking page has its own section for it.
    /// `pricesAreNextStep`: on the setup's Ready step services that only wait for values read as the next step (O4),
    /// not as missing; Booking page, where Go online validates, marks them missing.
    static func evaluate(
        slug: String?, linkCheck: LinkCheck = .unknown, setup: BookingSetup, services: ServicesReadiness,
        hoursAreStarter: Bool, hasBookableDay: Bool = true, hasName: Bool = true, whatsAppShown: Bool? = nil,
        pricesAreNextStep: Bool = false
    ) -> BookingReadiness {
        var entries = [Entry(item: .name, state: hasName ? .done : .missing)]
        entries += [
            Entry(item: .link, state: linkState(slug: slug, check: linkCheck)),
            Entry(item: .place, state: placeState(setup)),
            Entry(item: .services, state: servicesState(services, pricesAreNextStep: pricesAreNextStep)),
            Entry(item: .hours, state: !hasBookableDay ? .missing : hoursAreStarter ? .attention : .done)
        ]
        if let whatsAppShown { entries.append(Entry(item: .whatsApp, state: whatsAppShown ? .done : .open)) }
        return BookingReadiness(entries: entries)
    }

    static func servicesState(_ services: ServicesReadiness, pricesAreNextStep: Bool) -> State {
        if services.isMet { return .done }
        return pricesAreNextStep && services.gap == .noValue ? .nextStep : .missing
    }

    static func linkState(slug: String?, check: LinkCheck) -> State {
        guard let slug, !slug.isEmpty, BookingSlug.validate(slug) == nil else { return .missing }
        return check == .taken ? .missing : .done
    }

    /// Mode-aware: an address for her place (alone or with home visits), an area for home visits only. Required (D215,
    /// replacing D-D):
    /// a client must know where the visit happens, and the mode must be one she chose.
    static func placeState(_ setup: BookingSetup) -> State {
        guard let mode = setup.workplaceMode else { return .missing }
        let hasAddress = setup.location.map(BusinessLocationFormat.isComplete) ?? false
        let hasArea = !(setup.serviceArea ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let done = switch mode {
        case .studio: hasAddress
        case .clientHomes: hasArea
        case .both: hasAddress
        }
        return done ? .done : .missing
    }
}
