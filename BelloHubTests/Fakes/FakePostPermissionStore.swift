//
//  FakePostPermissionStore.swift
//  BelloHubTests
//

@testable import BelloHub
import Synchronization

/// The tick, in memory.
final class FakePostPermissionStore: PostPermissionStoring {
    private let value: Mutex<Bool>

    init(_ confirmed: Bool = false) {
        value = Mutex(confirmed)
    }

    func isConfirmed() -> Bool { value.withLock { $0 } }

    func setConfirmed(_ confirmed: Bool) { value.withLock { $0 = confirmed } }
}
