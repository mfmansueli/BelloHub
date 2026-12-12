//
//  DeviceApprovalService+Approve.swift
//  BelloHub
//

import Foundation

/// Her device's side (K6-K10). The push is a hint only: it opens the list, never acts on its payload. The join happens
/// only when she opened the request (a tapped notice, or "Show the number" on a sheet the app opened), so an iPad she
/// happened to open never locks her iPhone out. The value and commitment kept at the join live in the Keychain on this
/// device only, until the request ends (checklist 2).
extension DeviceApprovalService {
    /// Looks for an open request of her other devices (foreground, a push, a tapped notice). `tapped`: she opened the
    /// notice, so the sheet joins at once.
    func refreshIncoming(tapped: Bool = false) async {
        guard userID != nil, incoming == nil || step == .review, let deviceID = try? secrets.deviceID() else { return }
        let requests: [KeyRequest]
        do {
            requests = try await repository.keyRequests(deviceId: deviceID)
        } catch {
            if DeviceApprovalError.from(error) == .deviceRemoved { removedHere(refused: false) }
            return
        }
        let current = now()
        guard let request = requests.first(where: {
            $0.deviceId != deviceID && !KeyRequestTiming.isExpired($0.expiresAt, now: current)
                && KeyRequestCrypto.requestIdBytes($0.requestId) != nil && Bytes32.decode($0.commitment) != nil
        }) else { return }
        incoming = request
        // A request this iPhone joined before a relaunch goes on from its kept values.
        if (try? secrets.pendingJoins())?.contains(where: { $0.requestId == request.requestId }) == true {
            step = .joining
            followReveal()
        } else {
            step = .review
            if tapped { await join() }
        }
    }

    /// "Show the number", or the sheet opened from the notice: joins with a fresh value, keeping it and the
    /// commitment read before the join.
    func join() async {
        guard let request = incoming, step == .review || step == .failed,
              let deviceID = try? secrets.deviceID(), let commitment = Bytes32.decode(request.commitment)
        else { return }
        step = .joining
        let approverNonce = randomBytes(Bytes32.byteCount)
        let join = PendingJoin(
            requestId: request.requestId, approverNonce: approverNonce, commitment: commitment, joinedAt: now()
        )
        do {
            try secrets.savePendingJoins(((try? secrets.pendingJoins()) ?? []) + [join])
            try await repository.joinKeyRequest(
                requestId: request.requestId, deviceId: deviceID, nonce: Bytes32.encode(approverNonce)
            )
        } catch {
            forgetJoin(request.requestId)
            step = approvalStep(for: DeviceApprovalError.from(error))
            return
        }
        followReveal()
    }

    /// Reads the request until the new device revealed its key and value, then checks them against the commitment
    /// kept at the join (never one read again) and shows the number.
    func followReveal() {
        revealTask?.cancel()
        revealTask = Task { [weak self] in
            while let self, !Task.isCancelled, self.step == .joining {
                await self.readReveal()
                guard self.step == .joining else { return }
                try? await Task.sleep(for: KeyRequestTiming.pollInterval)
            }
        }
    }

    private func readReveal() async {
        guard let request = incoming, let deviceID = try? secrets.deviceID() else { return }
        guard let kept = ((try? secrets.pendingJoins()) ?? []).first(where: { $0.requestId == request.requestId })
        else {
            step = .failed
            return
        }
        if KeyRequestTiming.isExpired(request.expiresAt, now: now()) {
            finish(request.requestId, as: .expired)
            return
        }
        let requests: [KeyRequest]
        do {
            requests = try await repository.keyRequests(deviceId: deviceID)
        } catch {
            let failure = DeviceApprovalError.from(error)
            if failure != .network { finish(request.requestId, as: approvalStep(for: failure)) }
            return
        }
        guard let current = requests.first(where: { $0.requestId == request.requestId }) else {
            finish(request.requestId, as: .expired)
            return
        }
        guard current.isRevealed else { return }
        guard let publicKey = current.publicKey.flatMap(Bytes32.decode),
              let nonce = current.nonce.flatMap(Bytes32.decode),
              ConstantTime.equal(KeyRequestCrypto.commitment(publicKey: publicKey, nonce: nonce), kept.commitment),
              let number = KeyRequestCrypto.number(
                  requestId: request.requestId, commitment: kept.commitment, publicKey: publicKey, newNonce: nonce,
                  approverNonce: kept.approverNonce
              )
        else {
            // D348: a key that is not the one committed to is "It's not me", for her.
            await answer(refuse: true, failedCheck: true)
            return
        }
        incoming = current
        step = .comparing(number: number)
    }

    /// K8: a fresh Face ID right before sealing (checklist 3); a cancel seals nothing.
    func approve() async {
        guard let request = incoming, case .comparing = step, let deviceID = try? secrets.deviceID(),
              let kept = ((try? secrets.pendingJoins()) ?? []).first(where: { $0.requestId == request.requestId }),
              let publicKey = request.publicKey.flatMap(Bytes32.decode)
        else { return }
        let reason = String(interface: LocalizedStringResource("deviceApproval.faceIDReason"))
        switch await authenticator.authenticateForApproval(reason: reason) {
        case .success: break
        case .unavailable:
            step = .cannotApprove
            return
        case .cancelled, .failed:
            return
        }
        step = .approving
        do {
            let seed = try keys.currentSeed()
            let envelope = try KeyRequestCrypto.seal(
                seed: seed, to: publicKey, requestId: request.requestId, commitment: kept.commitment
            )
            try await repository.answerKeyRequest(requestId: request.requestId, deviceId: deviceID, envelope: envelope)
            finish(request.requestId, as: .approved)
        } catch {
            let failure = DeviceApprovalError.from(error)
            finish(request.requestId, as: failure == .network ? .failed : approvalStep(for: failure))
        }
    }

    /// "It's not me": refuses, which removes the asking device at once (D343); no Face ID (checklist 3).
    func refuse() async {
        await answer(refuse: true, failedCheck: false)
    }

    private func answer(refuse: Bool, failedCheck: Bool) async {
        guard let request = incoming, let deviceID = try? secrets.deviceID() else { return }
        do {
            try await repository.answerKeyRequest(requestId: request.requestId, deviceId: deviceID, envelope: nil)
            finish(request.requestId, as: failedCheck ? .checkFailed : .refused)
        } catch {
            let failure = DeviceApprovalError.from(error)
            finish(request.requestId, as: failure == .network ? .failed : approvalStep(for: failure))
        }
    }

    /// Closes the sheet; a request still open stays on the server until it expires or another device answers.
    func closeIncoming() {
        revealTask?.cancel()
        revealTask = nil
        incoming = nil
        step = .review
    }

    private func finish(_ requestId: String, as final: ApprovalStep) {
        revealTask?.cancel()
        revealTask = nil
        forgetJoin(requestId)
        step = final
    }

    private func approvalStep(for error: DeviceApprovalError) -> ApprovalStep {
        switch error {
        case .alreadyAnswered: return .answeredElsewhere
        case .expired: return .expired
        case .keyMismatch: return .checkFailed
        case .deviceRemoved:
            removedHere(refused: false)
            return .failed
        default: return .failed
        }
    }

    private func forgetJoin(_ requestId: String) {
        let left = ((try? secrets.pendingJoins()) ?? []).filter { $0.requestId != requestId }
        try? secrets.savePendingJoins(left)
    }

    /// At launch and sign-in: a kept value older than a request's life goes (checklist 2).
    func purgeOldJoins() {
        guard let joins = try? secrets.pendingJoins(), !joins.isEmpty else { return }
        let current = now()
        try? secrets.savePendingJoins(joins.filter {
            current.timeIntervalSince($0.joinedAt) < KeyRequestTiming.lifetime
        })
    }
}
