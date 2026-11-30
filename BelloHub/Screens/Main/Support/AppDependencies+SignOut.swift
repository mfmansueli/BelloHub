//
//  AppDependencies+SignOut.swift
//  BelloHub
//

import Foundation

extension AppDependencies {
    /// Account-bound memory leaves with the old session; development access must never pass to the next account.
    func signedInUserDidChange(from previous: String?, to current: String?) {
        #if DEBUG
        if previous != nil, previous != current { subscription.setProTestingEnabled(false) }
        #endif
        if let previous, current == nil {
            publishing.clearForSignOut(userID: previous)
            inbox.push.clearForSignOut(userID: previous)
            inbox.mailbox.clearForSignOut(userID: previous)
            inbox.bookings.clearForSignOut(userID: previous)
        }
    }

    /// What a sign-out still sends with her session once the app has left it (`RootViewModel.signOut`): the push token
    /// leaves the server. Read with her user id while she is still signed in. `-uiSlowAuth` makes the call slow, as a
    /// cold function or a bad network does, so a UI test can prove the sign-out never waits for it.
    func signOutFarewell(userID: String) -> (@MainActor () async -> Void)? {
        let unregister = inbox.push.unregisterBeforeSignOut(userID: userID)
        #if DEBUG
        if LaunchOptions.current.slowsAuth {
            return {
                try? await Task.sleep(for: LaunchOptions.slowAuthDelay)
                await unregister?()
            }
        }
        #endif
        return unregister
    }

    #if DEBUG
    /// The session of a UI-test launch: the development provider, slow under `-uiSlowAuth` as Firebase is on a slow
    /// network, so the busy states of the sign-in can be seen.
    static func uiTestSession(options: LaunchOptions, defaults: UserDefaults) -> SessionService {
        let delay = options.slowsAuth ? LaunchOptions.slowAuthDelay : nil
        return SessionService(provider: LocalDevAuthProvider(defaults: defaults, delay: delay), defaults: defaults)
    }
    #endif
}
