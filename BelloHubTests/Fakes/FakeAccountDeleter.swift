//
//  FakeAccountDeleter.swift
//  BelloHubTests
//

@testable import BelloHub
import os

/// A server that answers deletions from a script and remembers every request, so a test can check the Apple code
/// travelled and that nothing local was touched before the answer.
final class FakeAccountDeleter: AccountDeleting, Sendable {
    private struct State {
        var outcome: AccountDeletionOutcome
        var error: Error?
        var requests: [AccountDeletionRequest] = []
        var upcoming: Int
        var devices: Int?
        var previewError: Error?
    }

    private let state: OSAllocatedUnfairLock<State>

    init(
        outcome: AccountDeletionOutcome = .deleted, error: Error? = nil, upcoming: Int = 0, devices: Int? = nil,
        previewError: Error? = nil
    ) {
        state = OSAllocatedUnfairLock(initialState: State(
            outcome: outcome, error: error, upcoming: upcoming, devices: devices, previewError: previewError
        ))
    }

    var requests: [AccountDeletionRequest] { state.withLock { $0.requests } }

    func deleteAccount(_ request: AccountDeletionRequest) async throws -> AccountDeletionOutcome {
        try state.withLock { state in
            state.requests.append(request)
            if let error = state.error { throw error }
            return state.outcome
        }
    }
}

extension FakeAccountDeleter {
    func deletionPreview() async throws -> AccountDeletionPreview {
        try state.withLock { state in
            if let error = state.previewError { throw error }
            return AccountDeletionPreview(upcomingBookings: state.upcoming, signedInDevices: state.devices)
        }
    }
}

struct FakeServerError: Error {}
