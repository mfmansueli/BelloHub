//
//  OnlineBookingSwitch.swift
//  BelloHub
//

import Foundation

/// One "online booking" switch to send to the server for a phone, worked out from a client before and after a save
/// (CLIENTS-HEALTH-02). The server knows clients by phone, so a changed phone on a stopped client stops the new number
/// and releases the old one. Pure.
struct OnlineBookingSwitch: Equatable, Sendable {
    let phone: String
    let stopped: Bool

    static func changes(from previous: Client?, to updated: Client) -> [OnlineBookingSwitch] {
        let oldPhone = phone(previous?.phoneE164)
        let newPhone = phone(updated.phoneE164)
        let wasStopped = previous?.onlineBookingStopped ?? false
        var switches: [OnlineBookingSwitch] = []
        if let oldPhone, wasStopped, oldPhone != newPhone {
            switches.append(OnlineBookingSwitch(phone: oldPhone, stopped: false))
        }
        let changed = updated.onlineBookingStopped != wasStopped
        if let newPhone, changed || (updated.onlineBookingStopped && oldPhone != newPhone) {
            switches.append(OnlineBookingSwitch(phone: newPhone, stopped: updated.onlineBookingStopped))
        }
        return switches
    }

    private static func phone(_ value: String?) -> String? {
        guard let value, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return value
    }
}
