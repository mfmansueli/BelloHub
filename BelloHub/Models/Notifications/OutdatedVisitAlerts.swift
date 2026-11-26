//
//  OutdatedVisitAlerts.swift
//  BelloHub
//

/// JOURNEY-03: which pending "about to start" alerts a booking push makes wrong. The client moved or canceled the
/// booking on the web; until the app opens and plans again, the alert planned for the old time must not ring. Only
/// this app's next-visit alerts for that booking are named. Pure: the pending requests come in as ids.
enum OutdatedVisitAlerts {
    struct Pending: Equatable, Sendable {
        let identifier: String
        let bookingID: String?
    }

    static func identifiers(bookingID: String, pending: [Pending]) -> [String] {
        let prefix = PlannedNotification.identifierPrefix + "nextVisit."
        return pending
            .filter { $0.identifier.hasPrefix(prefix) && $0.bookingID == bookingID }
            .map(\.identifier)
    }
}
