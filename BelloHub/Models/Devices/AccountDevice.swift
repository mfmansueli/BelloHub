//
//  AccountDevice.swift
//  BelloHub
//

import Foundation

/// One of her devices (`devices/{uid}/tokens/{deviceId}`, D345): one app install. Written by the server only.
struct AccountDevice: Equatable, Identifiable, Hashable, Sendable {
    let deviceId: String
    /// An Apple model identifier; nil for an install registered before the device list existed.
    let model: String?
    let firstSeenAt: Date?
    let lastSeenAt: Date?

    var id: String { deviceId }
    var name: String { DeviceModelName.name(for: model) }
}
