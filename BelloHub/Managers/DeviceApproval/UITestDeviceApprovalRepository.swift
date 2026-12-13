//
//  UITestDeviceApprovalRepository.swift
//  BelloHub
//

#if DEBUG
import CryptoKit
import Foundation
import os

/// The other device and the server of a UI-test launch (`-uiDevices`), with the real cryptography: as her device it
/// joins with a fixed value and seals the UI-test seed to the revealed key, bound to the request; as a new device it
/// commits, reveals after the join and opens the envelope this iPhone sealed, so an approval that does not open fails
/// the test. DEBUG only.
final class UITestDeviceApprovalRepository: DeviceApprovalRepository, Sendable {
    static let requestId = "00000000-0000-4000-8000-0000000000a1"
    /// The UI-test seed (`AppDependencies.uiTestSeed`), the one the account's fingerprint names.
    private let seed: Data
    private let scenario: String
    private let thisDeviceID: String
    private let state = OSAllocatedUnfairLock(initialState: State())
    private let start = Date()

    private struct State {
        var reads = 0
        var commitment: Data?
        var revealedKey: Data?
        var joinedNonce: Data?
        var answered: String?
        var devices: [AccountDevice] = []
    }

    // The new device it plays as her device's counterpart (`approver`).
    private let otherKey = (try? Curve25519.KeyAgreement.PrivateKey(
        rawRepresentation: Data(repeating: 0x07, count: 32)
    )) ?? Curve25519.KeyAgreement.PrivateKey()
    private let otherNonce = Data(repeating: 0x08, count: 32)
    /// Its own value as her device (`newDevice`).
    private let approverNonce = Data(repeating: 0x03, count: 32)

    init(scenario: String, seed: Data, thisDeviceID: String) {
        self.scenario = scenario
        self.seed = seed
        self.thisDeviceID = thisDeviceID
        let day: TimeInterval = 86_400
        let now = Date()
        let devices = [
            AccountDevice(deviceId: thisDeviceID, model: "iPhone16,1", firstSeenAt: now.addingTimeInterval(-90 * day),
                          lastSeenAt: now),
            AccountDevice(deviceId: "00000000-0000-4000-8000-0000000000b2", model: "iPhone18,1",
                          firstSeenAt: now, lastSeenAt: now),
            AccountDevice(deviceId: "00000000-0000-4000-8000-0000000000b3", model: "iPhone14,5",
                          firstSeenAt: now.addingTimeInterval(-280 * day),
                          lastSeenAt: now.addingTimeInterval(-21 * day))
        ]
        state.withLock { $0.devices = scenario.hasPrefix("newDevice") ? [devices[2]] : devices }
    }

    private var expiresAt: Date {
        start.addingTimeInterval(scenario == "newDeviceExpired" ? 6 : 600)
    }

    // MARK: - This iPhone asks

    func createKeyRequest(deviceId: String, commitment: String, model: String) async throws
        -> (requestId: String, expiresAt: Date) {
        state.withLock { $0.commitment = Bytes32.decode(commitment) }
        return (Self.requestId, expiresAt)
    }

    func keyRequest(requestId: String, deviceId: String) async throws -> KeyRequestState {
        if Date() >= expiresAt {
            return KeyRequestState(status: .expired, expiresAt: expiresAt, approverNonce: nil, envelope: nil)
        }
        let read = state.withLock { current -> State in
            current.reads += 1
            return current
        }
        let (reads, revealed, commitment) = (read.reads, read.revealedKey, read.commitment)
        // Her other device opens the request on the second read, and answers two reads after the reveal.
        guard reads > 1 else {
            return KeyRequestState(status: .pending, expiresAt: expiresAt, approverNonce: nil, envelope: nil)
        }
        let nonce = Bytes32.encode(approverNonce)
        guard let revealed, let commitment, reads > 4, scenario != "newDeviceExpired" else {
            return KeyRequestState(status: .pending, expiresAt: expiresAt, approverNonce: nonce, envelope: nil)
        }
        if scenario == "newDeviceRefused" {
            return KeyRequestState(status: .refused, expiresAt: expiresAt, approverNonce: nil, envelope: nil)
        }
        let envelope = try KeyRequestCrypto.seal(
            seed: seed, to: revealed, requestId: requestId, commitment: commitment
        )
        return KeyRequestState(status: .approved, expiresAt: expiresAt, approverNonce: nil, envelope: envelope)
    }

    func revealKeyRequest(requestId: String, deviceId: String, publicKey: String, nonce: String) async throws {
        guard let key = Bytes32.decode(publicKey), let value = Bytes32.decode(nonce) else {
            throw DeviceApprovalError.server
        }
        let matches = state.withLock { current -> Bool in
            guard let commitment = current.commitment,
                  ConstantTime.equal(KeyRequestCrypto.commitment(publicKey: key, nonce: value), commitment)
            else { return false }
            current.revealedKey = key
            return true
        }
        guard matches else { throw DeviceApprovalError.keyMismatch }
    }

    // MARK: - A new device asks this iPhone

    func keyRequests(deviceId: String) async throws -> [KeyRequest] {
        guard scenario.hasPrefix("approver") else { return [] }
        let (joined, answered) = state.withLock { ($0.joinedNonce != nil, $0.answered) }
        guard answered == nil else { return [] }
        let publicKey = otherKey.publicKey.rawRepresentation
        let commitment = KeyRequestCrypto.commitment(publicKey: publicKey, nonce: otherNonce)
        // `approverMismatch`: the key revealed is not the one committed to, as a server in the middle would send.
        let revealedKey = scenario == "approverMismatch" ? Data(repeating: 0x09, count: 32) : publicKey
        return [KeyRequest(
            requestId: Self.requestId, deviceId: "00000000-0000-4000-8000-0000000000b2", model: "iPhone18,1",
            signedInWith: .apple, commitment: Bytes32.encode(commitment), joinedBy: joined ? deviceId : nil,
            publicKey: joined ? Bytes32.encode(revealedKey) : nil, nonce: joined ? Bytes32.encode(otherNonce) : nil,
            createdAt: start, expiresAt: expiresAt
        )]
    }

    func joinKeyRequest(requestId: String, deviceId: String, nonce: String) async throws {
        state.withLock { $0.joinedNonce = Bytes32.decode(nonce) }
    }

    func answerKeyRequest(requestId: String, deviceId: String, envelope: KeyEnvelope?) async throws {
        if let envelope {
            // The new device opens what this iPhone sealed, as the real one would.
            let commitment = KeyRequestCrypto.commitment(
                publicKey: otherKey.publicKey.rawRepresentation, nonce: otherNonce
            )
            let opened = try KeyRequestCrypto.open(
                envelope, with: otherKey, requestId: requestId, commitment: commitment
            )
            guard opened == seed else { throw DeviceApprovalError.server }
        }
        state.withLock { $0.answered = envelope == nil ? "refuse" : "approve" }
    }

    // MARK: - Devices

    func devices(uid: String) async throws -> [AccountDevice] {
        state.withLock { $0.devices }
    }

    func removeDevice(deviceId: String) async throws {
        state.withLock { $0.devices.removeAll { $0.deviceId == deviceId } }
    }

    func seedFingerprint(uid: String) async throws -> String? {
        SeedFingerprint.of(seed)
    }

    func setSeedFingerprint(_ fingerprint: String, replace: Bool) async throws {
        guard replace || fingerprint == SeedFingerprint.of(seed) else { throw DeviceApprovalError.seedMismatch }
    }
}
#endif
