//
//  FakePhotoLibrary.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Synchronization

/// Photos in memory: what was saved, and the answers of the next tries (none left: it saves).
final class FakePhotoLibrary: PhotoLibrarySaving {
    private let state: Mutex<(saved: [[Data]], errors: [PhotoLibrarySaveError])>

    init(errors: [PhotoLibrarySaveError] = []) {
        state = Mutex((saved: [], errors: errors))
    }

    var saved: [[Data]] { state.withLock { $0.saved } }

    func save(_ pictures: [Data]) async throws {
        let error = state.withLock { state -> PhotoLibrarySaveError? in
            guard state.errors.isEmpty else { return state.errors.removeFirst() }
            state.saved.append(pictures)
            return nil
        }
        if let error { throw error }
    }
}
