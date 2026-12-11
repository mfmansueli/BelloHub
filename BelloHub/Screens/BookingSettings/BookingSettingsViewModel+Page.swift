//
//  BookingSettingsViewModel+Page.swift
//  BelloHub
//

import Foundation

/// The page itself on Booking page (proposal B, D284): the thumbnail built from her data, the training she shows, and
/// what a paused page says.
extension BookingSettingsViewModel {
    /// The values a menu offers, with the current one always included (a value from an older version stays selectable).
    func options(_ standard: [Int], including current: Int) -> [Int] {
        Set(standard + [current]).sorted()
    }

    /// The services her page lists (`ServiceValue.isListed`, D256), in her order, for the preview's service menu.
    var previewableServices: [Service] {
        services.filter(ServiceValue.isListed).sorted { $0.position < $1.position }
    }

    /// Her trainings, in her order, and whether the page shows them.
    var trainings: [Credential] { CredentialRules.trainings(credentials) }
    var showsTraining: Bool { CredentialRules.showsOnPage(credentials, fallback: true) }

    /// The pause notice clients read (BB14), in the business language; nil while she takes bookings.
    var pausedLines: [String]? {
        guard !isAccepting else { return nil }
        return PolicyRuleText(localization: localization, professionalName: professionalName)
            .pausedNotice(until: returnDate, timeZone: timeZone)
    }

    /// The thumbnail, nil until her settings were read once (the skeleton shows meanwhile, BB15).
    func thumbnail(formatters: Formatters) -> PageThumbnail? {
        guard hasLoaded else { return nil }
        return PageThumbnail.make(PageThumbnail.Source(
            link: link?.display, displayName: displayName, businessName: businessName,
            professionName: professionName, place: setup.placeSummary, trainings: trainings,
            showsTraining: showsTraining, services: services, readiness: readiness, pausedLines: pausedLines
        ), formatters: formatters)
    }
}
