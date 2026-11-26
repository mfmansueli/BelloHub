//
//  InboxKeyViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// "Replace form key" on Privacy (docs/BREACH-PLAN.md section 4): she thinks someone else has the key her clients seal
/// their forms to, so the booking page switches to her next key at once. One action, asked once, with what happened
/// said plainly; nothing changes when the server cannot be reached.
@MainActor
@Observable
final class InboxKeyViewModel {
    private(set) var isReplacing = false
    /// The new key's id once the server took it: the code her booking form now shows.
    private(set) var replacedKeyID: String?
    private(set) var errorMessage: String?

    private let publishing: PublishingService

    init(publishing: PublishingService) {
        self.publishing = publishing
    }

    // MARK: - Actions

    /// For the confirmation button.
    func replace() {
        Task { await replaceAsync() }
    }

    func replaceAsync() async {
        guard !isReplacing else { return }
        isReplacing = true
        errorMessage = nil
        replacedKeyID = nil
        defer { isReplacing = false }
        do {
            replacedKeyID = try await publishing.replaceInboxKey().keyId
        } catch {
            errorMessage = Self.message(for: PublishingService.failure(for: error))
        }
    }

    // MARK: - Texts

    /// Offline gets its own line, because waiting for a connection is the fix; every other failure reads the same.
    static func message(for failure: PublishFailure) -> String {
        switch failure {
        case .offline:
            String(interface: LocalizedStringResource(
                "privacy.inboxKey.replace.offline",
                defaultValue: """
                Couldn't reach the booking server, so your form key did not change. Try again when you're online.
                """
            ))
        default:
            String(interface: LocalizedStringResource(
                "privacy.inboxKey.replace.failed",
                defaultValue: "Your form key could not be replaced and did not change. Try again in a moment."
            ))
        }
    }
}
