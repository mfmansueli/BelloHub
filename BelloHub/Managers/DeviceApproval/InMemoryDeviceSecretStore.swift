//
//  InMemoryDeviceSecretStore.swift
//  BelloHub
//

import Foundation
import os

/// `DeviceSecretStoring` in memory, for UI-test launches and previews (the simulator's Keychain outlives a test).
final class InMemoryDeviceSecretStore: DeviceSecretStoring, Sendable {
    private let state: OSAllocatedUnfairLock<(id: String?, joins: [PendingJoin])>

    init(deviceID: String? = nil) {
        state = OSAllocatedUnfairLock(initialState: (deviceID, []))
    }

    func deviceID() throws -> String {
        state.withLock { current in
            if let id = current.id { return id }
            let made = UUID().uuidString.lowercased()
            current.id = made
            return made
        }
    }

    func resetDeviceID() throws {
        state.withLock { $0.id = nil }
    }

    func pendingJoins() throws -> [PendingJoin] {
        state.withLock { $0.joins }
    }

    func savePendingJoins(_ joins: [PendingJoin]) throws {
        state.withLock { $0.joins = joins }
    }
}
