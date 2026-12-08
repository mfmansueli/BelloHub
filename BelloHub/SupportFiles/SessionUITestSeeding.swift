//
//  SessionUITestSeeding.swift
//  BelloHub
//

#if DEBUG
/// UI-test states of the session slice: a notification tapped on a cold start (`-uiNotificationTap`) and a session the
/// server ended (`-uiSessionExpired`) and an account deleted on another device (`-uiDeletedElsewhere`). DEBUG only.
enum SessionUITestSeeding {
    /// Before the app starts: the tap waits in `NotificationTapService`, as one from the AppDelegate does.
    @MainActor
    static func seedIfRequested(options: LaunchOptions) {
        guard let kind = options.notificationTap else { return }
        // `checkIn` is the app's own alert for Helena's check-in of `-uiInbox mailbox` (flow-mailbox).
        let userInfo = kind == NotificationRoute.checkInKind
            ? NotificationRoute.userInfo(local: kind, id: UITestInboxFixtures.checkinItemID)
            : [NotificationRoute.serverKindKey: kind]
        NotificationTapService.shared.receive(userInfo: userInfo)
    }

    /// After the saved session was read: the expiry needs a signed-in user.
    @MainActor
    static func afterStart(_ dependencies: AppDependencies, options: LaunchOptions) {
        if options.expiresSession { dependencies.session.expireForUITests() }
        if options.deletedElsewhere { dependencies.session.deleteElsewhereForUITests() }
    }
}
#endif
