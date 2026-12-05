//
//  PublishPayloads+Services.swift
//  BelloHub
//

import Foundation

/// The services as the page lists them: a plain service as before, and since D183/D184 a service's options and a
/// package's terms. New fields are sent only when used, so a catalog without options or packages publishes the same
/// request as before (the server refuses keys it does not know).
extension PublishPayloads {
    /// The services the page lists, in her order and within `servicesLimit`. A package goes only with its service:
    /// its first session is that service, so a package of a service that is off the page would book nothing.
    static func publishedServices(_ services: [Service]) -> [PublishProfileRequest.Service] {
        let listed = services.filter { $0.kind != .package }
        let sessions = Dictionary(listed.map { ($0.id, $0) }) { first, _ in first }
        let bookable = services.filter { $0.kind != .package || $0.package.flatMap { sessions[$0.serviceID] } != nil }
        return limited(bookable).map { service($0, sessionOf: $0.package.flatMap { sessions[$0.serviceID] }) }
    }

    /// Her category order as the page uses it (D182): every category of her services, in her order. Sent only once
    /// she has ordered them; nil leaves the page with first-seen order.
    static func categoryOrder(_ profile: ProfessionalProfile, services: [Service]) -> [String]? {
        guard let order = profile.categoryOrder, !order.isEmpty else { return nil }
        let names = ServiceCategoryBlocks.orderedCategories(of: services, order: order).map { clip($0, to: 60) }
        return names.isEmpty ? nil : Array(names.prefix(servicesLimit))
    }

    /// One service. A package takes the length and timing of the service its sessions are (`sessionOf`); a service
    /// with options is listed at its shortest option and its "from" price.
    private static func service(_ service: Service, sessionOf session: Service?) -> PublishProfileRequest.Service {
        let shape = session ?? service
        let minutes = min(max(ServiceOptionRules.shortestMinutes(shape), 5), 720)
        let timing = PublishTimingFields(shape.visitTiming, visibleMinutes: minutes)
        let options = ServiceOptionRules.hasOptions(service) ? ServiceOptionRules.options(of: service) : []
        return .init(
            id: service.id.uuidString.lowercased(),
            name: clip(service.name),
            category: service.category.isEmpty ? nil : clip(service.category),
            durationMinutes: minutes,
            price: options.isEmpty ? price(service) : optionsPrice(service),
            prepMinutes: timing.prepMinutes,
            cleanupMinutes: timing.cleanupMinutes,
            processingStartMinutes: timing.processingStartMinutes,
            processingMinutes: timing.processingMinutes,
            patchTestHoursBefore: service.requiresPatchTest ? min(max(service.patchTestHoursBefore, 1), 336) : nil,
            options: options.isEmpty ? nil : options.prefix(ServiceOptionRules.maximumOptions).map {
                option($0, showsPrice: service.priceDisplay == .show || service.priceDisplay == .startingFrom)
            },
            optionChoice: !options.isEmpty && ServiceOptionRules.choice(of: service) == .oneOrMore ? "oneOrMore" : nil,
            kind: service.kind == .package ? "package" : nil,
            package: service.kind == .package ? service.package.map(package) : nil
        )
    }

    private static func price(_ service: Service) -> PublishProfileRequest.Price? {
        switch service.priceDisplay {
        case .hide: nil
        case .onRequest: .init(display: "onRequest", amount: nil)
        case .show: service.priceAmount.map { .init(display: "show", amount: rounded($0)) }
        case .startingFrom: service.priceAmount.map { .init(display: "startingFrom", amount: rounded($0)) }
        }
    }

    /// A service with options shows "from" its lowest option, as `ServiceOptionRules.priceLabel` reads it.
    private static func optionsPrice(_ service: Service) -> PublishProfileRequest.Price? {
        switch ServiceOptionRules.priceLabel(service) {
        case .hidden: nil
        case .onRequest: .init(display: "onRequest", amount: nil)
        case .exact(let amount): .init(display: "show", amount: rounded(amount))
        case .startingFrom(let amount): .init(display: "startingFrom", amount: rounded(amount))
        }
    }

    private static func option(_ option: ServiceOption, showsPrice: Bool) -> PublishProfileRequest.PublishedOption {
        .init(
            id: option.id.uuidString.lowercased(), name: clip(option.name, to: 60),
            minutes: min(max(option.minutes, 5), 720), price: showsPrice ? option.priceAmount.map(rounded) : nil
        )
    }

    private static func package(_ terms: PackageTerms) -> PublishProfileRequest.Package {
        let sessions = PackageTerms.sessionsRange
        let weeks = PackageTerms.intervalWeeksRange
        return .init(
            serviceId: terms.serviceID.uuidString.lowercased(),
            sessions: min(max(terms.sessions, sessions.lowerBound), sessions.upperBound),
            intervalWeeks: min(max(terms.intervalWeeks, weeks.lowerBound), weeks.upperBound)
        )
    }
}
