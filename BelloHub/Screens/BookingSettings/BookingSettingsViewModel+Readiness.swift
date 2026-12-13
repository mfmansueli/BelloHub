//
//  BookingSettingsViewModel+Readiness.swift
//  BelloHub
//

import Foundation

/// The "Before going online" checklist of Booking page (D115): the same `BookingReadiness` as the setup's Ready step,
/// and what a Go online with something missing lights in it (`GoOnlineMinimums`, D261).
extension BookingSettingsViewModel {
    var hasConfiguredLink: Bool {
        !(setup.slug ?? "").isEmpty
    }

    /// Every required item is there (`GoOnlineMinimums`, D215).
    var isReadyToGoOnline: Bool {
        hasReadServices && missingMinimums.isEmpty
    }

    /// More active services than a page lists: Booking page says only the first ones show (SET-15).
    var leavesServicesOut: Bool { PublishPayloads.leavesServicesOut(services) }

    /// Her services as the list counts them, with the reason when none can be booked.
    var servicesReadiness: ServicesReadiness { ServicesReadiness(services: services) }

    var hasName: Bool { GoOnlineMinimums.hasName(displayName: displayName, businessName: businessName) }

    /// A saved link is hers on the server (it was checked when she saved it), so it reads as available. Services count
    /// only when a client can book them (`GoOnlineMinimums.bookable`).
    var readiness: BookingReadiness {
        BookingReadiness.evaluate(
            slug: setup.slug, linkCheck: setup.slug == nil ? .unknown : .available, setup: setup,
            services: servicesReadiness, hoursAreStarter: hoursAreStarter,
            hasBookableDay: GoOnlineMinimums.hasBookableDay(availability), hasName: hasName
        )
    }

    /// What her page still needs. Empty until the services were read, so Go online never lights the services row for
    /// a list that is still loading.
    var missingMinimums: [GoOnlineMinimums.Item] {
        guard hasReadServices else { return [] }
        return GoOnlineMinimums.missing(
            hasName: hasName, setup: setup, services: services, availability: availability
        )
    }

    /// Why no service can be booked, for the line of a page already online (B6).
    var servicesGap: GoOnlineMinimums.ServicesGap? { GoOnlineMinimums.servicesGap(services) }

    /// The services row opens Set prices while services wait for a value (V1), and Services otherwise.
    var servicesRowOpensSetPrices: Bool { hasReadServices && servicesReadiness.waitsForValues }

    // MARK: - Showing what is missing (D261)

    /// Go online and "See what's missing": lights the missing rows, in the list's order, and says which comes first
    /// (VoiceOver moves there). `warns`: a Go online, which also shows the warning line. `keepsLit`: Reduce Motion,
    /// where the outline comes with no animation and stays. Nil when nothing is missing.
    @discardableResult
    func showMissing(warns: Bool, keepsLit: Bool) -> BookingReadiness.Item? {
        let rows = MissingRows.rows(for: missingMinimums, in: readiness)
        guard let first = rows.first else { return nil }
        litItems = Set(rows)
        if warns { showsMissingLine = true }
        litTask?.cancel()
        guard !keepsLit else { return first }
        litTask = Task { [weak self, litDuration] in
            try? await Task.sleep(for: litDuration)
            guard !Task.isCancelled else { return }
            self?.litItems = []
        }
        return first
    }

    /// The lit rows that are still missing: a row she fixed while it was lit goes out.
    var litRows: Set<BookingReadiness.Item> {
        litItems.intersection(MissingRows.rows(for: missingMinimums, in: readiness))
    }

    /// The warning line counts what is still missing, so it goes away by itself once nothing is.
    var missingLineCount: Int? {
        guard showsMissingLine, !missingMinimums.isEmpty else { return nil }
        return missingMinimums.count
    }
}
