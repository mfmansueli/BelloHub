//
//  PageThumbnail.swift
//  BelloHub
//

import Foundation

/// What the native thumbnail of her page shows (MR-BB1, D284): drawn like the client's page (O6) from her own data on
/// the iPhone, so it works with no connection, and the part that needs attention carries the outline. Pure: the
/// booking page builds it from the same readiness rule as the checklist, so the thumbnail and the rows never disagree.
struct PageThumbnail: Equatable, Sendable {
    /// Each tappable part of the thumbnail, and where it leads (BB2): the same screens the rows open.
    enum Part: String, Hashable, Sendable, CaseIterable {
        case link, name, place, training, services, book, whatsApp
    }

    struct ServiceLine: Equatable, Sendable, Identifiable {
        let id: UUID
        let name: String
        let length: String
        /// Her price words, nil while the service waits for a value (then the "No price" chip).
        let price: String?
    }

    /// How many services the thumbnail lists; the page lists them all.
    static let shownServices = 3

    let link: String?
    let initials: String
    let name: String
    /// "Studio Bella · Esthetician".
    let detail: String?
    let place: String?
    /// "Brow design, Brow Academy, 2023 · +2".
    let training: String?
    let services: [ServiceLine]
    /// The pause notice clients read instead of the booking button (BB14); nil while she takes bookings.
    let pausedLines: [String]?
    /// Her first name, as the WhatsApp button says it.
    let firstName: String
    let attention: Set<Part>

    /// Everything the thumbnail is drawn from, as the booking page holds it.
    struct Source {
        var link: String?
        var displayName: String
        var businessName: String
        var professionName: String?
        var place: String?
        var trainings: [Credential] = []
        var showsTraining = true
        var services: [Service] = []
        var readiness = BookingReadiness(entries: [])
        var pausedLines: [String]?
    }

    static func make(_ source: Source, formatters: Formatters) -> PageThumbnail {
        let name = source.displayName.isEmpty ? source.businessName : source.displayName
        let detailParts = [source.displayName.isEmpty ? nil : source.businessName, source.professionName]
            .compactMap { $0?.isEmpty == false ? $0 : nil }
        return PageThumbnail(
            link: source.link, initials: Initials.make(from: name, locale: formatters.locale), name: name,
            detail: detailParts.isEmpty ? nil : detailParts.joined(separator: " · "), place: source.place,
            training: source.showsTraining ? trainingLine(source.trainings, locale: formatters.locale) : nil,
            services: serviceLines(source.services, formatters: formatters), pausedLines: source.pausedLines,
            firstName: name.split(separator: " ").first.map(String.init) ?? name,
            attention: attention(source.readiness)
        )
    }

    /// The first training with its details and how many more: the page lists them all.
    static func trainingLine(_ trainings: [Credential], locale: Locale) -> String? {
        guard let first = trainings.first else { return nil }
        let details = CredentialRules.details(of: first, locale: locale)
        let head = details.isEmpty ? first.title : "\(first.title), \(details)"
        return trainings.count > 1 ? "\(head) · +\(trainings.count - 1)" : head
    }

    /// The services her page lists (D256: waiting for a value shows too, with its chip), in her order.
    static func serviceLines(_ services: [Service], formatters: Formatters) -> [ServiceLine] {
        services.filter { $0.isActive && !$0.isPackage }
            .sorted { $0.position < $1.position }
            .prefix(shownServices)
            .map { service in
                ServiceLine(
                    id: service.id, name: service.name, length: formatters.minutes(service.durationMinutes),
                    price: ServiceValue.isMissing(service)
                        ? nil : ServicePriceLine(service).words(formatters: formatters, locale: formatters.locale)
                )
            }
    }

    /// The parts the readiness rule finds missing or waiting: the outline sits on the part itself.
    static func attention(_ readiness: BookingReadiness) -> Set<Part> {
        var parts: Set<Part> = []
        for entry in readiness.entries where entry.state == .missing || entry.state == .attention {
            switch entry.item {
            case .name: parts.insert(.name)
            case .link: parts.insert(.link)
            case .place: parts.insert(.place)
            case .services: parts.insert(.services)
            case .hours: parts.insert(.book)
            case .whatsApp: parts.insert(.whatsApp)
            }
        }
        return parts
    }
}
