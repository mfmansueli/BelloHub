//
//  FakeICloudAccount.swift
//  BelloHubTests
//

@testable import BelloHub
import os

/// The iPhone's iCloud account for `SyncStatusService`: a state the test sets, and a change it sends.
final class FakeICloudAccount: ICloudAccountSource {
    private let current: OSAllocatedUnfairLock<ICloudAccountState>
    private let continuation: AsyncStream<Void>.Continuation
    private let stream: AsyncStream<Void>

    init(_ state: ICloudAccountState) {
        current = OSAllocatedUnfairLock(initialState: state)
        (stream, continuation) = AsyncStream.makeStream(of: Void.self)
    }

    func state() async -> ICloudAccountState { current.withLock { $0 } }
    func changes() -> AsyncStream<Void> { stream }

    /// Signs in or out in Settings: the new state, then the change notification.
    func change(to state: ICloudAccountState) {
        current.withLock { $0 = state }
        continuation.yield()
    }
}
