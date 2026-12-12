//
//  DeviceApprovalService+NewDevice.swift
//  BelloHub
//

import CryptoKit
import Foundation

/// The new device's side (K4, K5, K14, K20-K23). Its temporary key and value live in memory only and end with the
/// request; the number is computed only with the value the server relayed from her device, after the reveal.
extension DeviceApprovalService {
    /// K4: opens a request and follows it every 2 seconds until the key arrives, it is refused or it expires. A second
    /// call while one runs does nothing; "Get a new number" (K20) calls it again after the first ended.
    func startAsking() {
        guard askTask == nil, userID != nil else { return }
        askPhase = .starting
        askTask = Task { [weak self] in
            await self?.runAsk()
            self?.askTask = nil
        }
    }

    /// Leaving K4 (signed out, the key arrived): the request's secrets leave memory.
    func stopAsking() {
        askTask?.cancel()
        askTask = nil
        asking = nil
        if case .approved = askPhase { return }
        askPhase = .idle
    }

    private func runAsk() async {
        if otherDevices.isEmpty { await loadDevices() }
        guard await openRequest() else { return }
        while !Task.isCancelled, asking != nil {
            if await keyArrivedThroughKeychain() { return }
            await followRequest()
            guard asking != nil, !Task.isCancelled else { return }
            try? await Task.sleep(for: KeyRequestTiming.pollInterval)
        }
    }

    /// A fresh key pair and value for this request only; the server gets the commitment alone (D348).
    private func openRequest() async -> Bool {
        guard let deviceID = try? secrets.deviceID() else {
            askPhase = .failed
            return false
        }
        let privateKey = makeKeyPair()
        let nonce = randomBytes(Bytes32.byteCount)
        let commitment = KeyRequestCrypto.commitment(
            publicKey: privateKey.publicKey.rawRepresentation, nonce: nonce
        )
        do {
            let created = try await repository.createKeyRequest(
                deviceId: deviceID, commitment: Bytes32.encode(commitment), model: model
            )
            asking = AskingRequest(
                requestId: created.requestId, privateKey: privateKey, nonce: nonce, commitment: commitment,
                expiresAt: created.expiresAt
            )
            askPhase = .waitingForJoin(expiresAt: created.expiresAt)
            return true
        } catch {
            handleAskError(DeviceApprovalError.from(error))
            return false
        }
    }

    /// One read of the request, and what it means for the screen.
    private func followRequest() async {
        guard let request = asking, let deviceID = try? secrets.deviceID() else { return }
        if KeyRequestTiming.isExpired(request.expiresAt, now: now()) {
            expire()
            return
        }
        let state: KeyRequestState
        do {
            state = try await repository.keyRequest(requestId: request.requestId, deviceId: deviceID)
        } catch {
            handleAskError(DeviceApprovalError.from(error))
            return
        }
        asking?.expiresAt = state.expiresAt
        switch state.status {
        case .pending:
            guard let approverNonce = state.approverNonce.flatMap(Bytes32.decode) else {
                askPhase = .waitingForJoin(expiresAt: state.expiresAt)
                return
            }
            await reveal(request, deviceID: deviceID, approverNonce: approverNonce, expiresAt: state.expiresAt)
        case .approved:
            guard let envelope = state.envelope else { return }
            await openEnvelope(envelope, request: request)
        case .refused:
            asking = nil
            removedHere(refused: true)
        case .expired:
            expire()
        }
    }

    /// Reveals once (a retry sends the same values) and shows the number made with her device's value.
    private func reveal(_ request: AskingRequest, deviceID: String, approverNonce: Data, expiresAt: Date) async {
        let publicKey = request.privateKey.publicKey.rawRepresentation
        if !request.revealed {
            do {
                try await repository.revealKeyRequest(
                    requestId: request.requestId, deviceId: deviceID, publicKey: Bytes32.encode(publicKey),
                    nonce: Bytes32.encode(request.nonce)
                )
                asking?.revealed = true
            } catch {
                handleAskError(DeviceApprovalError.from(error))
                return
            }
        }
        guard let number = KeyRequestCrypto.number(
            requestId: request.requestId, commitment: request.commitment, publicKey: publicKey,
            newNonce: request.nonce, approverNonce: approverNonce
        ) else { return }
        asking?.number = number
        askPhase = .comparing(number: number, expiresAt: expiresAt)
    }

    private func openEnvelope(_ envelope: KeyEnvelope, request: AskingRequest) async {
        let seed: Data
        do {
            seed = try KeyRequestCrypto.open(
                envelope, with: request.privateKey, requestId: request.requestId, commitment: request.commitment
            )
        } catch {
            asking = nil
            askPhase = .notHers
            return
        }
        asking = nil
        guard await acceptSeed(seed) else {
            askPhase = .notHers
            return
        }
        askPhase = .approved(byModel: otherDevices.count == 1 ? otherDevices.first?.name : nil)
        await onKeyArrived?()
    }

    private func expire() {
        let number = asking?.number
        asking = nil
        askPhase = .expired(number: number)
    }

    private func handleAskError(_ error: DeviceApprovalError) {
        switch error {
        case .deviceRemoved:
            asking = nil
            removedHere(refused: false)
        case .expired:
            expire()
        case .rateLimited(let seconds):
            asking = nil
            askPhase = .rateLimited(retryAfterSeconds: seconds)
        case .network, .notReady:
            // Offline for a moment, or the join is not there yet: the next read tries again.
            if asking == nil { askPhase = .failed }
        default:
            asking = nil
            askPhase = .failed
        }
    }

    /// iCloud Keychain may bring the key before her other device answers: then this iPhone opens on its own.
    private func keyArrivedThroughKeychain() async -> Bool {
        guard let seed = try? keys.store.loadSeed() else { return false }
        // A key already found not to be hers is not checked again every 2 seconds.
        let fingerprint = SeedFingerprint.of(seed)
        guard rejectedKeychainSeed != fingerprint else { return false }
        guard await acceptSeed(seed, alreadySaved: true) else {
            rejectedKeychainSeed = fingerprint
            return false
        }
        asking = nil
        askPhase = .approved(byModel: nil)
        await onKeyArrived?()
        return true
    }

    // MARK: - Keeping a seed (checklist 7)

    /// Keeps `seed` only if its fingerprint is the account's (constant time) and, when the vault holds records, it
    /// opens at least one. A compromised server can lie about the fingerprint, and a session thief's device can seal a
    /// seed of his choosing, so the records decide too.
    func acceptSeed(_ seed: Data, alreadySaved: Bool = false) async -> Bool {
        guard seed.count == KeyDerivation.entropyLength, let userID else { return false }
        // Unknown (offline) is not a yes: the next read tries again.
        let fingerprint: String?
        do {
            fingerprint = try await repository.seedFingerprint(uid: userID)
        } catch {
            return false
        }
        if let fingerprint, !SeedFingerprint.matches(seed, fingerprint: fingerprint) { return false }
        keys.installCandidate(seed)
        if let keyCheck, await !keyCheck.keyOpensVault() {
            keys.dropCandidate()
            return false
        }
        if !alreadySaved {
            do {
                try keys.keepCandidate(seed)
            } catch {
                keys.dropCandidate()
                return false
            }
        }
        await registerSeedFingerprint()
        return true
    }

    // MARK: - Recovery key (K14)

    /// The key AutoFill put in the field. True when it is hers and the app can open; the text is not kept.
    func useRecoveryKey(_ text: String) async -> Bool {
        guard let seed = RecoveryKeyCode.decode(text), await acceptSeed(seed) else { return false }
        stopAsking()
        await onKeyArrived?()
        return true
    }

    // MARK: - A new key (K23)

    /// Makes this iPhone's key the account's (`replace`, which needs a sign-in of the last 5 minutes, D347). Called
    /// by the lock after Face ID, with the key already in the Keychain.
    func replaceAccountKey() async -> DeviceApprovalError? {
        guard let fingerprint = try? keys.currentSeedFingerprint() else { return .server }
        do {
            try await repository.setSeedFingerprint(fingerprint, replace: true)
        } catch {
            return DeviceApprovalError.from(error)
        }
        if let userID { defaults.set(fingerprint, forKey: DefaultsKey.seedFingerprintSent + "." + userID) }
        seedMismatch = false
        stopAsking()
        return nil
    }
}
