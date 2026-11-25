//
//  DeliveredAlertsReading.swift
//  BelloHub
//

import Foundation

/// The server's mailbox alerts still shown in Notification Center (D67), so an item the server already rang for is not
/// announced again by the app (`MailboxLocalAlert`). Behind a protocol: tests and UI tests have no Notification Center
/// to read.
protocol DeliveredAlertsReading: Sendable {
    /// The item ids of the server mailbox alerts that are delivered and not cleared.
    func alertedMailboxItemIDs() async -> Set<String>
}
