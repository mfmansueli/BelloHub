//
//  DefaultsKey.swift
//  BelloHub
//

/// Every `UserDefaults` key of the app, in one place (CLAUDE.md section 2). Secrets, key material and tokens never go
/// here: they live in the Keychain. Names are namespaced by feature (`lock.enabled`) so a key is never reused by
/// accident, and none of them is ever renamed once shipped (an old value would be silently ignored).
enum DefaultsKey {
    /// The user id whose workspace setup finished on this phone. A different user signing in runs the setup again.
    static let setupCompletedUserID = "setup.completedUserID"
    /// The user id whose workspace this iPhone holds: claimed when her vault key is prepared for the onboarding, kept
    /// through sign-out, gone when the workspace is erased. Another Apple ID is stopped before anything is shown or
    /// written (D-B, ENTRY-ACCOUNT-03). Older installs only have `setupCompletedUserID`, which counts as the owner.
    static let workspaceOwnerUserID = "workspace.ownerUserID"
    /// Whether the app asks for Face ID or the passcode after it was in the background. Default on.
    static let lockEnabled = "lock.enabled"
    /// Seconds in the background before the lock returns (`LockPolicy.graceOptions`). Default 300
    /// (`LockPolicy.defaultGraceSeconds`).
    static let lockGraceSeconds = "lock.graceSeconds"
    /// D201: the fingerprint (a hash, never the key) of the key she chose to go on with when it opened none of her
    /// records ("Continue without them" on Locked). That key is not asked about again; the records it cannot open
    /// stay in the vault, sealed, and are left out of her lists.
    static let acceptedVaultKey = "vault.acceptedKey"
    /// The signed-in dummy user of `LocalDevAuthProvider`. Exists only in DEBUG builds.
    static let localDevUser = "session.localDevUser"
    /// The on-device assistant's preferences (`AIPreferences`, JSON). Absent means the defaults.
    static let aiPreferences = "ai.preferences"
    /// The user id whose booking page she put online from this phone (`PublishingService`). While it equals the
    /// signed-in
    /// user, changes to her page are published by themselves; stopping removes it.
    static let publishingOnlineUserID = "publishing.onlineUserID"
    /// The user id whose page she took offline from this phone (`PublishingService.stop()`), so the screens keep saying
    /// "Offline" (and not "Not online yet") after a relaunch; going online again removes it.
    static let publishingStoppedUserID = "publishing.stoppedUserID"
    /// When this device last published her page, the server's time, per user id (`PublishedHere`, D205).
    static let publishingPublishedAt = "publishing.publishedAt"
    /// The address she saved on this device that the server has not taken yet, per user id (`PublishedHere`, D205).
    static let publishingChosenSlug = "publishing.chosenSlug"
    /// Her notification choices (`NotificationPrefs` as JSON).
    static let notificationPrefs = "notifications.prefs"
    /// The check-in reminders she asked for after a visit (`[CheckInReminder]` as JSON: client ids and times).
    static let checkInReminders = "notifications.checkInReminders"
    /// When she put Home's free-registration card away, per count left (`[RegistrationNudge.Dismissal]` as JSON,
    /// FT-12).
    static let registrationNudgeDismissals = "registration.nudgeDismissals"
    /// "Hide names in Apple Calendar" (PRIV-02): mirrored events say "Bello Hub appointment" instead of the client's
    /// name. Notifications never carry names, whatever this says. Default on; the stored name is older than the label.
    static let hideNamesOnLockScreen = "notifications.hideNames"
    /// When a plan purchase came back pending (Ask to Buy, the bank's check), so Plan keeps saying so after a relaunch
    /// (`SubscriptionService`, `PendingPurchase`). A date only.
    static let planPendingPurchaseAt = "plan.pendingPurchaseAt"
    /// She ticked "I have the permission of the person in the photo to publish" (D143l): once, remembered.
    static let photoPostPermission = "photoPost.permission"
    /// Apple Calendar write-through switched on.
    static let appleCalendarEnabled = "integrations.appleCalendar"
    /// The language of the interface she chose in Language and region (`InterfaceLanguage.storageValue`): `"system"`
    /// or a localization id. A device setting, read before the vault opens (lock screen, welcome), so it stays when the
    /// account goes.
    static let interfaceLanguage = "interface.language"
    /// The `AppleLanguages` value the app itself last wrote, so a change made later in iOS Settings is recognized
    /// (`InterfaceLanguage.reconciled`).
    static let interfaceAppleLanguagesWritten = "interface.appleLanguagesWritten"
    /// The page behind the screens she chose in Appearance (`BackgroundChoice` raw value, D174). A device setting, read
    /// before the vault opens (welcome, lock), so it stays when the account goes. Absent means the mist.
    static let appearanceBackground = "appearance.background"
    /// Light, dark or the iPhone's own setting, as she chose in Appearance (`LightDarkChoice` raw value, D174). A
    /// device setting, like the background. Absent means the iPhone's.
    static let appearanceLightDark = "appearance.lightDark"
    /// This install's random id (`VaultDevice`), which marks the device that saved a version of a record (D209). A
    /// device value, so it stays when the account goes.
    static let vaultDeviceID = "vault.deviceID"
    /// The copies of a service or tag she chose to keep apart when "Same service twice" asked (`DuplicateGroup.key`,
    /// a string array, D211). She is asked again only when another copy appears.
    static let keptDuplicates = "duplicates.kept"

    /// Everything that belongs to the account and goes with it when the account is deleted. Device-wide settings
    /// (the lock) stay.
    static let clearedOnAccountDeletion = [
        setupCompletedUserID, workspaceOwnerUserID, localDevUser, notificationPrefs, hideNamesOnLockScreen,
        appleCalendarEnabled, aiPreferences, publishingOnlineUserID,
        publishingStoppedUserID, accountDeletionConfirmed, checkInReminders, planPendingPurchaseAt,
        registrationNudgeDismissals, photoPostPermission, acceptedVaultKey, publishingPublishedAt, publishingChosenSlug,
        keptDuplicates
    ]
    /// Per-user keys (`<prefix>.<userID>`) that go with the account: the setup in progress and the follow-up queue's
    /// decisions and visit closings (they name clients by id).
    static let prefixesClearedOnAccountDeletion = [
        onboardingProgress, followUpDecisions, visitClosings, timeZoneNoticeKept, sendQueueState
    ]
    /// The server already deleted this account (`"<userID>|<outcome>"`, `AccountService`): a retry after a wipe that
    /// failed or an app killed mid-way goes straight to the wipe instead of asking a server that no longer knows her.
    static let accountDeletionConfirmed = "account.deletionConfirmed"
    /// The user id whose account was deleted and whose iPhone was wiped (`AccountService`). Kept outside the cleared
    /// keys on purpose: an app killed before the session ended finds it at launch and signs out instead of opening the
    /// onboarding for an account that no longer exists (ENTRY-ACCOUNT-09). Removed at sign-out.
    static let deletedAccountUserID = "account.deletedUserID"
    /// The user id whose sign-out is still finishing (`SessionService.signOut`): the app already left her session, the
    /// provider still holds it for her last call to the server. A launch that finds it (the app was closed in between)
    /// ends the provider's session instead of opening hers again. Removed once the sign-out finished.
    static let endingSessionUserID = "session.endingUserID"
    /// Prefix of the per-user queue of writes waiting for the server (`OutboundQueue`, JSON): `<prefix>.<userID>`.
    static let outboundQueue = "inbox.outbound"
    /// Prefix of the per-user `InboxSnapshot` (`BookingSyncService`, JSON): `<prefix>.<userID>`.
    static let inboxSnapshot = "inbox.snapshot"
    /// Prefix of the per-user list of sealed items the phone could not open (`MailboxService`, JSON, ids and times
    /// only): `<prefix>.<userID>`.
    static let mailboxUndecryptable = "mailbox.undecryptable"
    /// Prefix of the per-user unfinished workspace setup (`OnboardingProgress`, JSON): `<prefix>.<userID>`.
    static let onboardingProgress = "onboarding.progress"
    /// Prefix of the per-user decisions about follow-up suggestions (`FollowUpDecision` by occurrence, JSON):
    /// `<prefix>.<userID>`.
    static let followUpDecisions = "followUps.decisions"
    /// Prefix of the per-user visits being closed in steps (`VisitClosing`, JSON): `<prefix>.<userID>`.
    static let visitClosings = "followUps.visitClosings"
    /// Prefix of the per-user state of the send queue (`SendQueueService.Stored`, JSON: decisions by occurrence, the
    /// channel she used last per client, the kinds she never sends a client; ids, dates and flags only, D176):
    /// `<prefix>.<userID>`.
    static let sendQueueState = "sendQueue.state"
    /// Prefix of the per-user FCM token the server knows (`PushService`): `<prefix>.<userID>`.
    static let pushRegisteredToken = "push.registeredToken"
    /// Prefix of the per-user pair of zones (business and iPhone) she chose to keep when the time-zone notice asked
    /// (`TimeZoneNoticeService`, JSON `TimeZoneMismatch.Pair`): `<prefix>.<userID>`. She is asked again only when one
    /// of the two zones changes.
    static let timeZoneNoticeKept = "timeZone.noticeKept"
    /// Where builds before SEC-33 kept the last proven plan state (`SubscriptionSnapshot`, JSON, D59). It now lives in
    /// the Keychain (`KeychainSubscriptionSnapshotStore`); the app only removes this value at launch, never reads it.
    static let legacySubscriptionSnapshot = "subscription.snapshot"
}
