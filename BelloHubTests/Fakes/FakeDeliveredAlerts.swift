//
//  FakeDeliveredAlerts.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// The server mailbox alerts a test says are in Notification Center.
struct FakeDeliveredAlerts: DeliveredAlertsReading {
    var ids: Set<String> = []

    func alertedMailboxItemIDs() async -> Set<String> { ids }
}
