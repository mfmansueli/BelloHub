//
//  RecoveryKeyService.swift
//  BelloHub
//

import Foundation
import Observation

/// The backup key screen's door to the seed (7.9, docs/06-PRIVACY-SECURITY.md section 4.2): the 12 words are handed
/// out only after Face ID or the passcode succeeded **on this call**, never cached. Restoring on an iPhone that has no
/// key (iCloud Keychain off, another Apple ID) also goes through here. Nothing in the everyday path asks for the words
/// (D61): the seed travels with her iCloud Keychain, so the app keeps no "saved" status and shows no reminder.
@MainActor
@Observable
final class RecoveryKeyService {
    private let keyManager: KeyManager
    private let biometrics: any BiometricAuthenticating

    init(keyManager: KeyManager, biometrics: any BiometricAuthenticating = LocalAuthenticationBiometrics()) {
        self.keyManager = keyManager
        self.biometrics = biometrics
    }

    var biometryKind: BiometryKind { biometrics.kind }

    // MARK: - Reveal

    enum RevealOutcome: Equatable {
        case revealed(RecoveryPhrase)
        case cancelled
        case notRecognized
        /// This iPhone has no seed: nothing to show, she must restore first.
        case noKey
    }

    /// Asks for Face ID or the passcode, then returns the words. `unavailable` (no passcode on the phone) counts as
    /// passed, as the app lock does: there is nothing stronger to ask for.
    func reveal() async -> RevealOutcome {
        let reason = String(interface: LocalizedStringResource(
            "recoveryKey.reason", defaultValue: "Show your backup key."
        ))
        switch await biometrics.authenticate(reason: reason) {
        case .success, .unavailable:
            do {
                return .revealed(try keyManager.recoveryPhrase())
            } catch {
                return .noKey
            }
        case .cancelled:
            return .cancelled
        case .failed:
            return .notRecognized
        }
    }

    // MARK: - Restore

    /// Installs the seed the words encode. The caller shows the parse error (`RecoveryPhrase.Failure`) by position.
    func restore(words text: String) throws {
        let phrase = try RecoveryPhrase(parsing: text)
        try keyManager.restore(from: phrase)
    }
}
