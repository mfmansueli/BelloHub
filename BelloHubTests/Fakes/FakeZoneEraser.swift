//
//  FakeZoneEraser.swift
//  BelloHubTests
//

@testable import BelloHub
import os

/// Stands in for CloudKit's zone deletion: records which containers were asked, and can fail like an offline iPhone.
final class FakeZoneEraser: SyncedZoneErasing {
    struct Offline: Error {}

    private let state = OSAllocatedUnfairLock(initialState: [String]())
    private let fails: Bool

    init(fails: Bool = false) {
        self.fails = fails
    }

    var erasedContainers: [String] { state.withLock { $0 } }

    func eraseSyncedZone(containerID: String) async throws {
        state.withLock { $0.append(containerID) }
        if fails { throw Offline() }
    }
}
