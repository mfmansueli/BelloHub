//
//  SharedWebCredentialSaver.swift
//  BelloHub
//

import Foundation
import Security

/// `RecoveryKeySaving` through the shared web credential save (`SecAddSharedWebCredential`), the call that shows
/// iOS's own "Save password?" sheet for a `webcredentials` domain of the app. Deprecated from iOS 26.2 in favour of
/// `ASCredentialDataManager`; the app's minimum is 26.0, so this is the one call every supported iOS has. Move when the
/// minimum reaches 26.2.
struct SharedWebCredentialSaver: RecoveryKeySaving {
    enum Failure: Error, Equatable {
        case declined
    }

    func save(password: String, account: String) async throws {
        try await store(password: password, account: account)
    }

    func remove(account: String) async throws {
        try await store(password: nil, account: account)
    }

    private func store(password: String?, account: String) async throws {
        let failed: Bool = await withCheckedContinuation { continuation in
            SecAddSharedWebCredential(
                RecoveryKeyManager.host as CFString, account as CFString, password as CFString?
            ) { error in
                continuation.resume(returning: error != nil)
            }
        }
        if failed { throw Failure.declined }
    }
}
