//
//  DeviceSecretStoring.swift
//  BelloHub
//

import Foundation

/// What this install keeps about itself on the multi-device path (security checklist 2): its device id (D345) and, on
/// her device, the value and commitment it kept when it joined a request. Never synced, never in UserDefaults (an
/// iPhone backup restored on a new phone would bring the old id and its removed note).
protocol DeviceSecretStoring: Sendable {
    /// This install's id, made on first use.
    func deviceID() throws -> String
    /// A removed device starts again with a new id at its next sign-in.
    func resetDeviceID() throws
    func pendingJoins() throws -> [PendingJoin]
    func savePendingJoins(_ joins: [PendingJoin]) throws
}
