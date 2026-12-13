//
//  RemoteDeviceApprovalRepository.swift
//  BelloHub
//

import Foundation

/// The device and key-request functions for real (API.md 6.6, 6.9) and the two documents the owner reads directly:
/// her device list and the account's seed fingerprint (section 8). It decides nothing.
struct RemoteDeviceApprovalRepository: DeviceApprovalRepository {
    private let client: any CallableClient
    private let firestore: any FirestoreClient

    /// API.md 6.6: at most 10 devices per account; SEC-29: never more than this many requests are looked at.
    static let maxRows = 10

    init(client: any CallableClient, firestore: any FirestoreClient) {
        self.client = client
        self.firestore = firestore
    }

    func createKeyRequest(deviceId: String, commitment: String, model: String) async throws
        -> (requestId: String, expiresAt: Date) {
        let answer: Created = try await perform(
            "createKeyRequest", CreateRequest(deviceId: deviceId, commitment: commitment, model: model)
        )
        guard KeyRequestCrypto.requestIdBytes(answer.requestId) != nil else { throw DeviceApprovalError.server }
        return (answer.requestId, answer.expiresAt)
    }

    func keyRequest(requestId: String, deviceId: String) async throws -> KeyRequestState {
        try await perform("getKeyRequest", RequestRef(requestId: requestId, deviceId: deviceId))
    }

    func revealKeyRequest(requestId: String, deviceId: String, publicKey: String, nonce: String) async throws {
        let _: Acknowledged = try await perform(
            "revealKeyRequest", Reveal(requestId: requestId, deviceId: deviceId, publicKey: publicKey, nonce: nonce)
        )
    }

    func keyRequests(deviceId: String) async throws -> [KeyRequest] {
        let answer: RequestList = try await perform("getKeyRequests", DeviceRef(deviceId: deviceId))
        return Array(answer.requests.prefix(Self.maxRows))
    }

    func joinKeyRequest(requestId: String, deviceId: String, nonce: String) async throws {
        let _: Acknowledged = try await perform(
            "joinKeyRequest", Join(requestId: requestId, deviceId: deviceId, nonce: nonce)
        )
    }

    func answerKeyRequest(requestId: String, deviceId: String, envelope: KeyEnvelope?) async throws {
        let _: Answered = try await perform(
            "answerKeyRequest",
            Answer(requestId: requestId, deviceId: deviceId, answer: envelope == nil ? "refuse" : "approve",
                   envelope: envelope)
        )
    }

    func devices(uid: String) async throws -> [AccountDevice] {
        let rows: [Data]
        do {
            rows = try await firestore.list(path: "devices/\(uid)/tokens", limit: Self.maxRows)
        } catch {
            throw DeviceApprovalError.from(error)
        }
        return rows.compactMap { try? CallableJSON.decoder.decode(DeviceRow.self, from: $0) }.map {
            AccountDevice(deviceId: $0.deviceId ?? $0.id, model: $0.model, firstSeenAt: $0.firstSeenAt,
                          lastSeenAt: $0.lastSeenAt)
        }
    }

    func removeDevice(deviceId: String) async throws {
        let _: Acknowledged = try await perform("removeDevice", DeviceRef(deviceId: deviceId))
    }

    func seedFingerprint(uid: String) async throws -> String? {
        let row: Data?
        do {
            row = try await firestore.document(path: "accounts/\(uid)")
        } catch {
            throw DeviceApprovalError.from(error)
        }
        guard let row else { return nil }
        return (try? CallableJSON.decoder.decode(AccountRow.self, from: row))?.seedFingerprint
    }

    func setSeedFingerprint(_ fingerprint: String, replace: Bool) async throws {
        let _: FingerprintAnswer = try await perform(
            "setSeedFingerprint", Fingerprint(fingerprint: fingerprint, replace: replace ? true : nil)
        )
    }

    private func perform<Request: Encodable, Response: Decodable>(
        _ function: String, _ request: Request
    ) async throws -> Response {
        do {
            return try await client.call(function, request)
        } catch {
            throw DeviceApprovalError.from(error)
        }
    }

    // MARK: - Wire shapes (API.md 6.6, 6.9)

    private struct CreateRequest: Encodable { let deviceId, commitment, model: String }
    private struct Created: Decodable { let requestId: String; let expiresAt: Date }
    private struct RequestRef: Encodable { let requestId, deviceId: String }
    private struct DeviceRef: Encodable { let deviceId: String }
    private struct Reveal: Encodable { let requestId, deviceId, publicKey, nonce: String }
    private struct Join: Encodable { let requestId, deviceId, nonce: String }
    private struct Answer: Encodable {
        let requestId, deviceId, answer: String
        let envelope: KeyEnvelope?
    }
    private struct RequestList: Decodable { let requests: [KeyRequest] }
    private struct Acknowledged: Decodable {}
    private struct Answered: Decodable { let status: String }
    private struct Fingerprint: Encodable {
        let fingerprint: String
        let replace: Bool?
    }
    private struct FingerprintAnswer: Decodable { let fingerprint: String }
    private struct DeviceRow: Decodable {
        let id: String
        let deviceId: String?
        let model: String?
        let firstSeenAt: Date?
        let lastSeenAt: Date?
    }
    private struct AccountRow: Decodable { let seedFingerprint: String? }
}
