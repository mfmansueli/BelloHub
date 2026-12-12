//
//  FakeKeyRequestServer.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import os

/// The server between a test's two devices (API.md 6.9): it keeps what each side sent and relays it as the functions
/// do (join before reveal, one joiner, a refusal removes the asker), so two `DeviceApprovalService`s run their whole
/// exchange against it. `tamperedPublicKey` plays a server that swaps the revealed key (D348).
final class FakeKeyRequestServer: DeviceApprovalRepository, Sendable {
    struct Request: Sendable {
        var deviceId: String
        var model: String
        var commitment: String
        var expiresAt: Date
        var joinedBy: String?
        var approverNonce: String?
        var publicKey: String?
        var nonce: String?
        var status: KeyRequestState.Status = .pending
        var envelope: KeyEnvelope?
    }

    struct State: Sendable {
        var requests: [String: Request] = [:]
        var fingerprint: String?
        var removed: Set<String> = []
        var answers = 0
        var tamperedPublicKey: String?
        var devices: [AccountDevice] = []
    }

    let state: OSAllocatedUnfairLock<State>

    init(fingerprint: String?, devices: [AccountDevice] = []) {
        state = OSAllocatedUnfairLock(initialState: State(fingerprint: fingerprint, devices: devices))
    }

    var answers: Int { state.withLock { $0.answers } }
    var removed: Set<String> { state.withLock { $0.removed } }

    func createKeyRequest(deviceId: String, commitment: String, model: String) async throws
        -> (requestId: String, expiresAt: Date) {
        let id = UUID().uuidString.lowercased()
        let expiresAt = Date().addingTimeInterval(KeyRequestTiming.lifetime)
        state.withLock {
            $0.requests[id] = Request(deviceId: deviceId, model: model, commitment: commitment, expiresAt: expiresAt)
        }
        return (id, expiresAt)
    }

    func keyRequest(requestId: String, deviceId: String) async throws -> KeyRequestState {
        try state.withLock { current in
            guard let request = current.requests[requestId], request.deviceId == deviceId else {
                throw DeviceApprovalError.expired
            }
            return KeyRequestState(
                status: request.status, expiresAt: request.expiresAt, approverNonce: request.approverNonce,
                envelope: request.envelope
            )
        }
    }

    func revealKeyRequest(requestId: String, deviceId: String, publicKey: String, nonce: String) async throws {
        try state.withLock { current in
            guard current.requests[requestId]?.approverNonce != nil else { throw DeviceApprovalError.notReady }
            current.requests[requestId]?.publicKey = publicKey
            current.requests[requestId]?.nonce = nonce
        }
    }

    func keyRequests(deviceId: String) async throws -> [KeyRequest] {
        state.withLock { current in
            let open = current.requests.filter { $0.value.deviceId != deviceId && $0.value.status == .pending }
            return open.map { id, request in
                KeyRequest(
                    requestId: id, deviceId: request.deviceId, model: request.model, signedInWith: .apple,
                    commitment: request.commitment, joinedBy: request.joinedBy,
                    publicKey: request.publicKey.map { current.tamperedPublicKey ?? $0 }, nonce: request.nonce,
                    createdAt: request.expiresAt.addingTimeInterval(-KeyRequestTiming.lifetime),
                    expiresAt: request.expiresAt
                )
            }
        }
    }

    func joinKeyRequest(requestId: String, deviceId: String, nonce: String) async throws {
        try state.withLock { current in
            guard let request = current.requests[requestId] else { throw DeviceApprovalError.expired }
            if let joined = request.joinedBy, joined != deviceId { throw DeviceApprovalError.alreadyAnswered }
            current.requests[requestId]?.joinedBy = deviceId
            current.requests[requestId]?.approverNonce = nonce
        }
    }

    func answerKeyRequest(requestId: String, deviceId: String, envelope: KeyEnvelope?) async throws {
        try state.withLock { current in
            guard let request = current.requests[requestId], request.joinedBy == deviceId || envelope == nil else {
                throw DeviceApprovalError.alreadyAnswered
            }
            current.answers += 1
            if let envelope {
                current.requests[requestId]?.status = .approved
                current.requests[requestId]?.envelope = envelope
            } else {
                current.requests[requestId]?.status = .refused
                current.removed.insert(request.deviceId)
            }
        }
    }

    func devices(uid: String) async throws -> [AccountDevice] {
        state.withLock { $0.devices }
    }

    func removeDevice(deviceId: String) async throws {
        state.withLock {
            $0.removed.insert(deviceId)
            $0.devices.removeAll { $0.deviceId == deviceId }
        }
    }

    func seedFingerprint(uid: String) async throws -> String? {
        state.withLock { $0.fingerprint }
    }

    func setSeedFingerprint(_ fingerprint: String, replace: Bool) async throws {
        try state.withLock { current in
            if let kept = current.fingerprint, kept != fingerprint, !replace { throw DeviceApprovalError.seedMismatch }
            current.fingerprint = fingerprint
        }
    }
}
