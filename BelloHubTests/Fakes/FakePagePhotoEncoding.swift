//
//  FakePagePhotoEncoding.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Synchronization

/// A page photo "encoder" that hands the source back unchanged (or nothing), and counts how often it was asked, so the
/// publishing tests can see which bytes would travel and that a photo is encoded once.
final class FakePagePhotoEncoding: PagePhotoEncoding {
    private struct State {
        var fails = false
        var calls = 0
    }

    private let state = Mutex(State())

    var fails: Bool {
        get { state.withLock { $0.fails } }
        set { state.withLock { $0.fails = newValue } }
    }

    var calls: Int { state.withLock { $0.calls } }

    func pagePhoto(from source: Data) async -> Data? {
        state.withLock { state in
            state.calls += 1
            return state.fails ? nil : source
        }
    }
}
