//
//  ScriptedPhotoLibrary.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// `-uiPhotoLibrary saves`, `refuses` or `failsOnce`: Photos in a UI test, where the system's permission dialog is not
/// ours to answer. DEBUG only; it never ships.
actor ScriptedPhotoLibrary: PhotoLibrarySaving {
    enum Answer: String {
        case saves
        case refuses
        case failsOnce
    }

    private let answer: Answer
    private var hasFailed = false

    init(answer: Answer) {
        self.answer = answer
    }

    func save(_ pictures: [Data]) async throws {
        switch answer {
        case .saves: break
        case .refuses: throw PhotoLibrarySaveError.refused
        case .failsOnce:
            guard hasFailed else {
                hasFailed = true
                throw PhotoLibrarySaveError.failed
            }
        }
    }
}
#endif
