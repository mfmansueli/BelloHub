//
//  ServicesViewModel+Deletion.swift
//  BelloHub
//

import Foundation

/// What the delete dialog says about a service (SET-14): who still uses it.
extension ServicesViewModel {
    /// The visits still to come that use `service`: they stay booked, with its name, if she deletes it.
    func upcomingVisitCount(for service: Service) -> Int {
        upcomingVisits[service.id] ?? 0
    }

    /// The people on her waitlist who asked for `service`: they stay on the list if she deletes it.
    func waitingCount(for service: Service) -> Int {
        waitingPeople[service.id] ?? 0
    }
}
