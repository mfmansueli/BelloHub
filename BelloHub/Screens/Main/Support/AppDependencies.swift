//
//  AppDependencies.swift
//  BelloHub
//

import Foundation

/// The Services of the app session, built in one place so `RootView` creates them once and distributes them with
/// `.environment(...)`. UI-test launches get in-memory versions; nothing else about the app changes.
@MainActor
struct AppDependencies {
    let session: SessionService
    let keyManager: KeyManager
    let appLock: AppLockService
    let permissions: PermissionService
    let vault: VaultService
    /// The vault's iCloud sync (D102), for Privacy and the iCloud-full line on Home.
    let sync: SyncStatusService
    let profile: ProfileService
    let registration: ClientRegistrationService
    let bookingSetup: BookingSetupService
    let appointments: AppointmentService
    let timeBlocks: TimeBlockService
    let messages: MessageService
    let agendaDigest: AgendaDigestService
    let notifications: NotificationService
    let treatmentTools: TreatmentTools
    let publishing: PublishingService
    let subscription: SubscriptionService
    let recoveryKey: RecoveryKeyService
    let account: AccountService
    let notificationSettings: NotificationSettingsService
    let calendar: CalendarIntegrationService
    let export: DataExportService
    let inbox: InboxServices
    let language: InterfaceLanguageService
    let defaults: UserDefaults

    /// The app's one set, built on first use. `RootView.init` can run more than once (SwiftUI re-creates the view
    /// value when the scene re-evaluates, which a change of the interface language does), and building again would
    /// make throwaway services and, in a UI-test launch, wipe the defaults the test just wrote.
    static let shared = make()

    static func make(options: LaunchOptions = .current) -> AppDependencies {
        #if DEBUG
        if options.isUITesting { return makeForUITests(options: options).connected() }
        #endif
        return makeLive().connected()
    }

    /// Links between Services that are built apart (read on use, no ownership).
    private func connected() -> AppDependencies {
        // A manual visit goes to the booking site only while her page is online (D-E).
        inbox.clientLinks.isBookingPageLive = { [weak publishing] in publishing?.state.isLive ?? false }
        // Messages and the quick-reply preview carry her booking link only while the page is online (SET-08).
        bookingSetup.isPageLive = { [weak publishing] in publishing?.state.isLive ?? false }
        // A hand-added visit registered for a message goes with the business zone and her language (D62-6).
        inbox.clientLinks.registrationContext = { [weak profile] in
            let current = profile?.profile
            let language = current.flatMap { AppLocalization(rawValue: $0.appLocaleID) } ?? .en
            return (CalendarSettings(profile: current).timeZoneID, language.rawValue)
        }
        // "Stop online booking" for a client reaches the server through the outbound queue (CLIENTS-HEALTH-02).
        registration.onlineBooking = inbox.bookings
        // D61: the free registrations decided on this iPhone reach the booking server as "hold new online clients",
        // and clients who arrive from the booking page change the count.
        registration.newClientHold = inbox.bookings
        inbox.bookings.clientsDidArrive = { [weak registration] in await registration?.refreshUsage() }
        // SET-02: her New bookings / Cancellations switches and quiet hours reach the server's pushes.
        notificationSettings.serverPrefs = inbox.bookings
        return self
    }

    private static func makeLive() -> AppDependencies {
        let defaults = UserDefaults.standard
        let keyStore = KeychainKeyStore()
        let keyManager = KeyManager(store: keyStore)
        let vault = VaultService.live(keyManager: keyManager)
        let sync = makeLiveSync(vault: vault)
        let session = SessionService(provider: AuthProviderFactory.make(defaults: defaults), defaults: defaults)
        let tokens = SessionIDTokenProvider(session: session)
        let client = URLSessionCallableClient(tokens: tokens)
        let profile = ProfileService(vault: vault)
        let permissions = PermissionService()
        let appointments = AppointmentService(vault: vault)
        let timeBlocks = TimeBlockService(vault: vault)
        let subscription = makeLiveSubscription(defaults: defaults)
        return AppDependencies(
            session: session,
            keyManager: keyManager,
            appLock: AppLockService(keyManager: keyManager, defaults: defaults),
            permissions: permissions,
            vault: vault, sync: sync, profile: profile,
            registration: .init(
                vault: vault, subscription: subscription, allowance: KeychainRegistrationAllowanceStore(),
                nudges: DefaultsRegistrationNudgeStore(defaults: defaults)
            ),
            bookingSetup: BookingSetupService(vault: vault),
            appointments: appointments,
            timeBlocks: timeBlocks,
            messages: MessageService(vault: vault),
            agendaDigest: AgendaDigestService(appointments: appointments, timeBlocks: timeBlocks, vault: vault),
            notifications: makeNotifications(
                appointments: appointments, vault: vault, permissions: permissions, profile: profile, defaults: defaults
            ),
            treatmentTools: TreatmentTools.make(),
            publishing: makePublishing(
                repository: RemoteBookingRepository(client: client), vault: vault, keys: keyManager, session: session,
                defaults: defaults
            ),
            subscription: subscription,
            recoveryKey: RecoveryKeyService(keyManager: keyManager),
            account: AccountService(
                vault: vault, keyManager: keyManager, keyStore: keyStore, deleter: makeAccountDeleter(client: client),
                defaults: defaults
            ),
            notificationSettings: NotificationSettingsService(permissions: permissions, defaults: defaults),
            calendar: CalendarIntegrationService(appointments: appointments, vault: vault, defaults: defaults),
            export: DataExportService(vault: vault),
            inbox: makeLiveInbox(client: client, tokens: tokens, keys: keyManager, vault: vault,
                                 appointments: appointments),
            language: .live(defaults: defaults),
            defaults: defaults
        )
    }

    /// CloudKit's own events and the iCloud account when the vault syncs; a fixed "not syncing" when it opened on this
    /// iPhone only.
    private static func makeLiveSync(vault: VaultService) -> SyncStatusService {
        guard vault.syncsWithICloud else { return SyncStatusService(source: NoSyncEvents(), initial: .localOnly) }
        return SyncStatusService(
            source: CloudKitSyncMonitor(), account: CloudKitAccountMonitor(containerID: VaultCloud.containerID),
            initial: .syncing
        )
    }

    private static func makeLiveInbox(
        client: any CallableClient, tokens: SessionIDTokenProvider, keys: KeyManager,
        vault: VaultService, appointments: AppointmentService
    ) -> InboxServices {
        let server = RemoteInboxRepository(client: client, firestore: URLSessionFirestoreClient(tokens: tokens))
        return InboxServices.make(repository: server, keys: keys, vault: vault, appointments: appointments,
                                  pushProvider: makePushProvider())
    }

    /// StoreKit for the purchase and the signed facts, the iPhone for the verdict (D59): nothing about a purchase goes
    /// to our server. The last proven state lives in the Keychain (SEC-33); the copy builds before it kept in
    /// UserDefaults is dropped unread, since an edited backup could have set it.
    /// The local alerts with her switches and check-in reminders in the session's defaults (R2-02): a store left on
    /// `.standard` wrote past the UI-test suite, so one test run's choices stayed on the simulator.
    private static func makeNotifications(
        appointments: AppointmentService, vault: VaultService, permissions: PermissionService, profile: ProfileService,
        defaults: UserDefaults, scheduler: any NotificationScheduling = UserNotificationScheduler()
    ) -> NotificationService {
        NotificationService(
            appointments: appointments, vault: vault, permissions: permissions, profile: profile,
            prefs: DefaultsNotificationPrefsStore(defaults: defaults), scheduler: scheduler,
            checkIns: DefaultsCheckInReminderStore(defaults: defaults)
        )
    }

    private static func makeLiveSubscription(defaults: UserDefaults) -> SubscriptionService {
        defaults.removeObject(forKey: DefaultsKey.legacySubscriptionSnapshot)
        return SubscriptionService(
            provider: StoreKitSubscriptionProvider(),
            verifier: DeviceSubscriptionVerifier(store: KeychainSubscriptionSnapshotStore()),
            defaults: defaults
        )
    }

    /// The server deletes her account. A `-devLogin` run (DEBUG) carries a fake token the server rightly refuses, so it
    /// clears only the iPhone, as a UI test does.
    private static func makeAccountDeleter(client: any CallableClient) -> any AccountDeleting {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-devLogin") { return OfflineAccountDeleter() }
        #endif
        return RemoteAccountDeleter(client: client)
    }

    /// What the page is published from; her sign-in phone stands in for her clients' WhatsApp (D62-1).
    /// Her booking page publisher. The page's source and the form key replacement read the same `KeyManager`, so both
    /// see one inbox key generation. `tuning` shortens the debounce and the retries for UI-test launches.
    private static func makePublishing(
        repository: any BookingRepository, vault: VaultService, keys: KeyManager, session: SessionService,
        defaults: UserDefaults, tuning: (debounce: Duration, retryDelays: [Duration])? = nil
    ) -> PublishingService {
        let source = VaultPublishingSource(
            vault: vault, keys: keys, signInPhone: { [weak session] in session?.user?.phoneE164 }
        )
        guard let tuning else {
            return PublishingService(repository: repository, source: source, keys: keys, defaults: defaults)
        }
        return PublishingService(
            repository: repository, source: source, keys: keys, defaults: defaults,
            debounce: tuning.debounce, retryDelays: tuning.retryDelays
        )
    }

    /// The Firebase Messaging token source, also handed to `PushBridge` because the AppDelegate (outside the view
    /// tree) forwards the APNs token to it.
    private static func makePushProvider() -> FirebaseMessagingManager {
        let provider = FirebaseMessagingManager()
        PushBridge.shared.provider = provider
        return provider
    }

    #if DEBUG
    /// A fixed seed, so the in-memory vault of a test launch is readable after a relaunch.
    static let uiTestSeed = Data(repeating: 0x42, count: 16)
    static let uiTestSuite = "app.bellohub.uitests"

    /// In memory; with `-uiStorageUnavailable` it fails at launch and opens on Try again (ENTRY-08).
    private static func uiTestVault(options: LaunchOptions) -> VaultService {
        options.storageUnavailable
            ? VaultService(repository: nil, open: { InMemoryClientRecordRepository() })
            : VaultService(repository: InMemoryClientRecordRepository())
    }

    private static func makeForUITests(options: LaunchOptions) -> AppDependencies {
        let defaults = UserDefaults(suiteName: uiTestSuite) ?? .standard
        if !options.keepsState { defaults.removePersistentDomain(forName: uiTestSuite) }
        let keyStore = InMemoryKeyStore(seed: uiTestSeed)
        let keyManager = KeyManager(store: keyStore)
        let vault = uiTestVault(options: options)
        let sync = SyncStatusService(source: NoSyncEvents(), initial: uiTestSyncStatus(options.uiSync))
        let profile = ProfileService(vault: vault)
        let permissions = PermissionService(provider: UITestPermissionProvider())
        let appointments = AppointmentService(vault: vault)
        let timeBlocks = TimeBlockService(vault: vault)
        let biometrics = UITestBiometrics(mode: options.biometricsMode.flatMap(UITestBiometrics.Mode.init) ?? .success)
        let subscription = SubscriptionService.preview(scenario: options.uiPlan)
        let inbox = makeUITestInbox(
            options: options, keyManager: keyManager, vault: vault, appointments: appointments, defaults: defaults
        )
        let session = SessionService(provider: LocalDevAuthProvider(defaults: defaults), defaults: defaults)
        // The card's dismissals go to the test suite, which each launch empties: `.standard` would keep a card put
        // away in one run hidden in every later run on that simulator.
        let nudges = DefaultsRegistrationNudgeStore(defaults: defaults)
        return AppDependencies(
            session: session,
            keyManager: keyManager,
            appLock: AppLockService(keyManager: keyManager, biometrics: biometrics, defaults: defaults),
            permissions: permissions,
            vault: vault, sync: sync, profile: profile,
            registration: ClientRegistrationService(vault: vault, subscription: subscription, nudges: nudges),
            bookingSetup: BookingSetupService(vault: vault),
            appointments: appointments,
            timeBlocks: timeBlocks,
            messages: MessageService(vault: vault, sender: UITestMessageSender()),
            agendaDigest: AgendaDigestService(appointments: appointments, timeBlocks: timeBlocks, vault: vault),
            notifications: makeNotifications(
                appointments: appointments, vault: vault, permissions: permissions, profile: profile,
                defaults: defaults, scheduler: UITestNotificationScheduler()
            ),
            treatmentTools: TreatmentTools.make(),
            publishing: makePublishing(
                repository: uiTestBookingServer(options: options), vault: vault, keys: keyManager, session: session,
                defaults: defaults, tuning: (debounce: .milliseconds(300), retryDelays: [.seconds(2)])
            ),
            subscription: subscription,
            recoveryKey: RecoveryKeyService(keyManager: keyManager, biometrics: biometrics),
            account: AccountService(
                vault: vault, keyManager: keyManager, keyStore: keyStore,
                deleter: OfflineAccountDeleter(upcomingBookings: options.uiUpcomingBookings ?? 0), defaults: defaults
            ),
            notificationSettings: NotificationSettingsService(permissions: permissions, defaults: defaults),
            calendar: uiTestCalendar(appointments: appointments, vault: vault, defaults: defaults),
            export: DataExportService(vault: vault),
            inbox: inbox,
            // The UI-test defaults suite; the simulator's own language list is never written by a test launch.
            language: InterfaceLanguageService(defaults: defaults, systemDefaults: nil),
            defaults: defaults
        )
    }

    /// `-uiSync full` and the others fix the iCloud status of a UI-test launch (docs/13 flow 19); with none it is up to
    /// date, so no screen shows an iCloud line it was not asked for.
    private static func uiTestSyncStatus(_ name: String?) -> SyncStatus {
        switch name {
        case "syncing": .syncing
        case "offline": .offline
        case "signedOut": .iCloudUnavailable
        case "full": .iCloudFull
        case "error": .error
        case "off": .localOnly
        default: .synced(nil)
        }
    }

    /// Apple Calendar granted without a dialog and kept in memory, so a UI test never touches the simulator's calendar.
    private static func uiTestCalendar(
        appointments: AppointmentService, vault: VaultService, defaults: UserDefaults
    ) -> CalendarIntegrationService {
        CalendarIntegrationService(
            provider: UITestCalendarAccess(), writer: UITestCalendarWriter(), appointments: appointments, vault: vault,
            defaults: defaults
        )
    }

    /// No network in a UI test: either the in-memory fake server (`-uiOnline fake`) or none at all.
    private static func uiTestBookingServer(options: LaunchOptions) -> any BookingRepository {
        switch options.uiOnline {
        case "fake": UITestBookingRepository()
        case "returning": UITestBookingRepository(slug: "maria")
        default: OfflineBookingRepository()
        }
    }

    /// The inbox of a UI-test launch: the in-memory inbox server when `-uiInbox` names a scenario, none otherwise.
    private static func makeUITestInbox(
        options: LaunchOptions, keyManager: KeyManager, vault: VaultService, appointments: AppointmentService,
        defaults: UserDefaults
    ) -> InboxServices {
        let scenario = options.uiInbox.flatMap(UITestInboxRepository.Scenario.init(rawValue:))
        let inbox: any InboxRepository = scenario.map { scenario -> any InboxRepository in
            let server = UITestInboxRepository(
                scenario: scenario, publicKey: { try keyManager.currentInboxPublicKey() }
            )
            server.actOnTheWebWhenTheAppLeaves()
            return server
        } ?? OfflineInboxRepository()
        return InboxServices.make(
            repository: inbox, keys: keyManager, vault: vault, appointments: appointments,
            pushProvider: NoPushTokenProvider(), defaults: defaults, retryDelays: [.seconds(2)], pollInterval: nil,
            notifier: UITestNotificationPoster()
        )
    }
    #endif
}
