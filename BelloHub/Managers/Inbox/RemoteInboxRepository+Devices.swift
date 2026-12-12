//
//  RemoteInboxRepository+Devices.swift
//  BelloHub
//

import Foundation

/// Her device's push token (API.md 6.6): registered with this install's id and model, removed at sign-out.
extension RemoteInboxRepository {
    /// SEC-16, D345: the only way this iPhone's token reaches the server, with this install's id and model. A removed
    /// install hears `DEVICE_REMOVED`, which the device service turns into the local drop (checklist 1).
    func registerDevice(fcmToken: String, locale: String?) async throws {
        let request = RegisterDeviceRequest(
            fcmToken: fcmToken, platform: "ios", locale: locale, deviceId: try? device.deviceID(),
            model: DeviceModelIdentifier.current
        )
        do {
            let _: DeviceAcknowledged = try await client.call("registerDevice", request)
        } catch let error as ServerError {
            if error == .unexpected(code: "DEVICE_REMOVED") {
                NotificationCenter.default.post(name: .deviceRemovedHere, object: nil)
            }
            throw RemoteBookingRepository.map(error)
        }
    }

    func unregisterDevice(fcmToken: String) async throws {
        let _: DeviceAcknowledged = try await perform(
            "unregisterDevice", UnregisterDeviceRequest(fcmToken: fcmToken)
        )
    }
}

private struct RegisterDeviceRequest: Encodable {
    let fcmToken: String
    let platform: String
    let locale: String?
    let deviceId: String?
    let model: String?
}

private struct UnregisterDeviceRequest: Encodable { let fcmToken: String }

private struct DeviceAcknowledged: Decodable {}
