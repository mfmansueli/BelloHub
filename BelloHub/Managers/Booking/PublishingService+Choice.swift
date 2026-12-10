//
//  PublishingService+Choice.swift
//  BelloHub
//

import Foundation

// MARK: - Her choice: online or offline

/// What this device remembers of her choice, per user, and the actions that change it.
extension PublishingService {
    /// Writes the address the server holds into her booking setup (D205): the address, then the business time zone.
    typealias AddressAdopter = @MainActor (_ slug: String, _ timeZoneID: String) async throws -> Void

    /// Publishes her page now and keeps it published. Fire-and-forget for buttons.
    func goOnline() {
        Task { await goOnlineAsync() }
    }

    func goOnlineAsync() async {
        guard let userID else { return }
        wantsOnline = true
        defaults.set(userID, forKey: DefaultsKey.publishingOnlineUserID)
        defaults.removeObject(forKey: DefaultsKey.publishingStoppedUserID)
        await syncNow()
    }

    /// Sign-out: also forgets that she was online, so the next person to sign in on this phone starts offline.
    func clearForSignOut(userID: String) {
        for key in [DefaultsKey.publishingOnlineUserID, DefaultsKey.publishingStoppedUserID]
        where defaults.string(forKey: key) == userID {
            defaults.removeObject(forKey: key)
        }
        PublishedHere(defaults: defaults).forget(userID: userID)
        clear()
    }

    /// She took this page offline from this phone, and has not gone online since.
    var wasStopped: Bool {
        guard let userID else { return false }
        return defaults.string(forKey: DefaultsKey.publishingStoppedUserID) == userID
    }

    func forgetWanting() {
        wantsOnline = false
        defaults.removeObject(forKey: DefaultsKey.publishingOnlineUserID)
    }
}
