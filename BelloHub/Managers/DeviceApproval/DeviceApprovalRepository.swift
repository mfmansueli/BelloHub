//
//  DeviceApprovalRepository.swift
//  BelloHub
//

import Foundation

/// The server side of a new device getting her vault key, and of her device list (API.md 6.6 and 6.9). Every call
/// throws `DeviceApprovalError`. Only `DeviceApprovalService` calls it.
protocol DeviceApprovalRepository: Sendable {
    // MARK: New device (N)

    /// Opens a request with the commitment only (D348); a device has one open request, a new one replaces it.
    func createKeyRequest(deviceId: String, commitment: String, model: String) async throws
        -> (requestId: String, expiresAt: Date)
    /// The asking device's own request.
    func keyRequest(requestId: String, deviceId: String) async throws -> KeyRequestState
    /// Reveals the key and value behind the commitment, once her device joined.
    func revealKeyRequest(requestId: String, deviceId: String, publicKey: String, nonce: String) async throws

    // MARK: Her device (O)

    /// The open requests of her other devices (never this device's own), at most 10.
    func keyRequests(deviceId: String) async throws -> [KeyRequest]
    /// Joins with her own fresh value; only the first device to join can approve.
    func joinKeyRequest(requestId: String, deviceId: String, nonce: String) async throws
    /// Approve with the sealed seed, or refuse ("It's not me"), which removes the asking device.
    func answerKeyRequest(requestId: String, deviceId: String, envelope: KeyEnvelope?) async throws

    // MARK: Devices and the seed fingerprint

    /// Her devices (`devices/{uid}/tokens`).
    func devices(uid: String) async throws -> [AccountDevice]
    func removeDevice(deviceId: String) async throws
    /// The account's seed fingerprint, nil when no device set one yet.
    func seedFingerprint(uid: String) async throws -> String?
    /// Sets it the first time; the same value again is fine; another is `seedMismatch` unless `replace` (K23).
    func setSeedFingerprint(_ fingerprint: String, replace: Bool) async throws
}
