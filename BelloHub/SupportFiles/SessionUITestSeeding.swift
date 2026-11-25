//
//  SessionUITestSeeding.swift
//  BelloHub
//

#if DEBUG
/// UI-test states of the session slice: a notification tapped on a cold start (`-uiNotificationTap`) and a session the
/// server ended (`-uiSessionExpired`). DEBUG only.
enum SessionUITestSeeding {
    /// Before the app starts: the tap waits in `NotificationTapService`, as one from the AppDelegate does.
    @MainActor
    static func seedIfRequested(options: LaunchOptions) {
        guard let kind = options.notificationTap else { return }
        NotificationTapService.shared.receive(userInfo: [NotificationRoute.serverKindKey: kind])
    }

    /// After the saved session was read: the expiry needs a signed-in user.
    @MainActor
    static func afterStart(_ dependencies: AppDependencies, options: LaunchOptions) {
        if options.expiresSession { dependencies.session.expireForUITests() }
    }
}
#endif
