//
//  PackageRules.swift
//  BelloHub
//

import Foundation

/// The rules of a package (D184): which services can be one, which choices the form offers, what is wrong with a
/// draft, how a draft becomes the stored entry and how a package reads in a list. A package is stored as a `Service`
/// of kind `.package` that names its service; it takes that service's name and length, so the page and the e-mails
/// read it the same, and `title(of:among:)` follows a later rename of the service. Pure.
enum PackageRules {
    /// The intervals the form offers, in weeks.
    static let intervalOptions = [1, 2, 3, 4, 5, 6, 8, 12]

    /// How the package price can show: like a service price, but never hidden (a package with no price says
    /// "on request").
    static let priceDisplayOptions: [PriceDisplay] = [.show, .startingFrom, .onRequest]

    /// The services a package can be of: plain services, in her order.
    static func baseServices(among services: [Service]) -> [Service] {
        ServiceRules.ordered(services.filter { !$0.isPackage })
    }

    static func intervalOptions(including current: Int) -> [Int] {
        intervalOptions.contains(current) ? intervalOptions : (intervalOptions + [current]).sorted()
    }

    /// The service the package is of, when it still exists.
    static func base(of package: Service, among services: [Service]) -> Service? {
        guard let id = package.package?.serviceID else { return nil }
        return services.first { $0.id == id && !$0.isPackage }
    }

    /// The package's name in a list: its service's name today, or the name it was saved with.
    static func title(of package: Service, among services: [Service]) -> String {
        base(of: package, among: services)?.name ?? package.name
    }

    /// What a treatment plan takes from a package (D184): its service, sessions and interval. Nil for a service.
    static func planTerms(of package: Service) -> PackageTerms? {
        package.isPackage ? package.package : nil
    }

    static func issues(
        in draft: PackageDraft, among services: [Service], editing id: UUID? = nil, locale: Locale
    ) -> [PackageFormIssue] {
        var found: [PackageFormIssue] = []
        let base = baseServices(among: services).first { $0.id == draft.serviceID }
        if base == nil { found.append(.noService) }
        let taken = services.contains {
            $0.isPackage && $0.id != id && $0.package?.serviceID == draft.serviceID
                && $0.package?.sessions == draft.sessions
        }
        if base != nil, taken { found.append(.duplicate) }
        if PriceInput(draft.priceText, locale: locale).isInvalid { found.append(.priceInvalid) }
        return found
    }

    /// The stored package, or nil when the draft has an issue. `existing` keeps its id and place.
    static func build(
        _ draft: PackageDraft, among services: [Service], editing existing: Service? = nil, locale: Locale,
        makeID: () -> UUID = UUID.init
    ) -> Service? {
        guard issues(in: draft, among: services, editing: existing?.id, locale: locale).isEmpty,
              let base = baseServices(among: services).first(where: { $0.id == draft.serviceID }) else { return nil }
        let sessions = min(max(draft.sessions, PackageTerms.sessionsRange.lowerBound),
                           PackageTerms.sessionsRange.upperBound)
        let weeks = min(max(draft.intervalWeeks, PackageTerms.intervalWeeksRange.lowerBound),
                        PackageTerms.intervalWeeksRange.upperBound)
        return Service(
            id: existing?.id ?? makeID(),
            name: base.name,
            durationMinutes: ServiceOptionRules.shortestMinutes(base),
            priceAmount: PriceInput(draft.priceText, locale: locale).amount,
            priceDisplay: priceDisplayOptions.contains(draft.priceDisplay) ? draft.priceDisplay : .onRequest,
            followUpWeeks: nil,
            remindBeforeAfterPhotos: false,
            aftercareTemplate: nil,
            isActive: draft.isActive,
            position: existing?.position ?? PositionRules.next(after: services),
            kind: .package,
            package: PackageTerms(serviceID: base.id, sessions: sessions, intervalWeeks: weeks)
        )
    }
}
