//
//  FakeApprovalAuthenticator.swift
//  BelloHubTests
//

@testable import BelloHub
import os

/// Face ID as a test scripts it, counting the times it was asked.
final class FakeApprovalAuthenticator: ApprovalAuthenticating, Sendable {
    private let state: OSAllocatedUnfairLock<(result: BiometricResult, asks: Int)>

    init(_ result: BiometricResult = .success) {
        state = OSAllocatedUnfairLock(initialState: (result, 0))
    }

    var asks: Int { state.withLock { $0.asks } }

    func authenticateForApproval(reason: String) async -> BiometricResult {
        state.withLock {
            $0.asks += 1
            return $0.result
        }
    }
}
