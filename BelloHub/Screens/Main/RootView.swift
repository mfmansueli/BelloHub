//
//  RootView.swift
//  BelloHub
//

import SwiftUI

/// State gate for the whole app: welcome → sign-in → setup → locked → app (`RootGate`). It creates the app-session
/// Services once, as `@State`, and distributes them with `.environment(...)`; screens never create their own.
struct RootView: View {
    @State private var session: SessionService
    @State private var keyManager: KeyManager
    @State private var appLock: AppLockService
    @State private var permissions: PermissionService
    @State private var vault: VaultService
    @State private var profile: ProfileService
    @State private var registration: ClientRegistrationService
    @State private var bookingSetup: BookingSetupService
    @State private var appointments: AppointmentService
    @State private var subscription: SubscriptionService
    @State private var recoveryKey: RecoveryKeyService
    @State private var account: AccountService
    @State private var notificationSettings: NotificationSettingsService
    @State private var calendar: CalendarIntegrationService
    @State private var export: DataExportService
    @State private var timeBlocks: TimeBlockService
    @State private var messages: MessageService
    @State private var publishing: PublishingService
    @State private var agendaDigest: AgendaDigestService
    @State private var notifications: NotificationService
    @State private var bookingSync: BookingSyncService
    @State private var mailbox: MailboxService
    @State private var push: PushService
    @State private var clientDeletion: ClientDataDeletionService
    @State private var language: InterfaceLanguageService
    @State private var navigation: MainNavigation
    @State private var followUpQueue: FollowUpQueueService
    @State private var sendQueue: SendQueueService
    @State private var options: OptionCatalogService
    @State private var timeZoneNotice: TimeZoneNoticeService
    @State private var toasts: ToastService
    @State private var model: RootViewModel
    /// The app was open in this session, so a lock covers it instead of replacing it (`LockCoverPresenter`).
    @State private var keepsAppUnderLock = false
    private let regions: RegionCatalog
    private let dependencies: AppDependencies

    @Environment(\.scenePhase) private var scenePhase

    init() {
        let dependencies = AppDependencies.shared
        self.dependencies = dependencies
        _session = State(initialValue: dependencies.session)
        _keyManager = State(initialValue: dependencies.keyManager)
        _appLock = State(initialValue: dependencies.appLock)
        _permissions = State(initialValue: dependencies.permissions)
        _vault = State(initialValue: dependencies.vault)
        _profile = State(initialValue: dependencies.profile)
        _registration = State(initialValue: dependencies.registration)
        _bookingSetup = State(initialValue: dependencies.bookingSetup)
        _appointments = State(initialValue: dependencies.appointments)
        _subscription = State(initialValue: dependencies.subscription)
        _recoveryKey = State(initialValue: dependencies.recoveryKey)
        _account = State(initialValue: dependencies.account)
        _notificationSettings = State(initialValue: dependencies.notificationSettings)
        _calendar = State(initialValue: dependencies.calendar)
        _export = State(initialValue: dependencies.export)
        _timeBlocks = State(initialValue: dependencies.timeBlocks)
        _messages = State(initialValue: dependencies.messages)
        _publishing = State(initialValue: dependencies.publishing)
        _agendaDigest = State(initialValue: dependencies.agendaDigest)
        _notifications = State(initialValue: dependencies.notifications)
        _bookingSync = State(initialValue: dependencies.inbox.bookings)
        _mailbox = State(initialValue: dependencies.inbox.mailbox)
        _push = State(initialValue: dependencies.inbox.push)
        _clientDeletion = State(initialValue: dependencies.inbox.clientDeletion)
        _language = State(initialValue: dependencies.language)
        #if DEBUG
        let initialTab = LaunchOptions.current.initialTab.flatMap(MainTab.init(rawValue:)) ?? .home
        _navigation = State(initialValue: MainNavigation(selection: initialTab))
        #else
        _navigation = State(initialValue: MainNavigation())
        #endif
        let defaults = dependencies.defaults
        _followUpQueue = State(initialValue: FollowUpQueueService(defaults: defaults, vault: dependencies.vault))
        _sendQueue = State(initialValue: SendQueueService(defaults: dependencies.defaults))
        _options = State(initialValue: OptionCatalogService(vault: dependencies.vault))
        let regions = (try? RegionCatalog.loadBundled()) ?? RegionCatalog(presets: [])
        _timeZoneNotice = State(initialValue: .forApp(defaults: dependencies.defaults, regions: regions))
        #if DEBUG
        _toasts = State(initialValue: .live(holdsForUITests: LaunchOptions.current.uiToastHold))
        #else
        _toasts = State(initialValue: .live())
        #endif
        _model = State(initialValue: RootViewModel(
            session: dependencies.session, appLock: dependencies.appLock, keyManager: dependencies.keyManager,
            profile: dependencies.profile, vault: dependencies.vault,
            farewell: { dependencies.signOutFarewell(userID: $0) }
        ))
        self.regions = regions
    }

    var body: some View {
        // S69: a failed publish of her change says so wherever she is (toasts.md, T5). The privacy cover is a window
        // above everything the app shows, sheets, the toast and the Locked window included (SEC-2).
        content.belloScrollEdge().publishFailureToaster().toastHost()
        .launchOpening(isReady: model.stage != .loading || !vault.isAvailable)
        .privacyCover()
        .environment(toasts)
        .environment(session)
        .environment(keyManager)
        .environment(appLock)
        .environment(permissions)
        .environment(vault).environment(dependencies.sync)
        .environment(profile)
        .environment(registration)
        .environment(bookingSetup)
        .environment(appointments)
        .environment(timeBlocks)
        .environment(messages)
        .environment(agendaDigest)
        .environment(notifications)
        .environment(bookingSync)
        .environment(mailbox)
        .environment(push)
        .environment(clientDeletion)
        .environment(dependencies.inbox.clientLinks)
        .environment(dependencies.inbox.formLinks).environment(dependencies.inbox.formResponses)
        .treatmentTools(dependencies.treatmentTools)
        .environment(\.photoPostTools, .make(defaults: dependencies.defaults))
        .environment(publishing)
        .environment(subscription)
        .environment(recoveryKey)
        .environment(account)
        .environment(notificationSettings)
        .environment(calendar)
        .environment(export)
        .environment(language)
        .environment(navigation)
        .environment(followUpQueue).environment(sendQueue)
        .environment(options).environment(dependencies.avatarPhotos).environment(dependencies.forms)
        .environment(DiagnosticsService.shared)
        .environment(timeZoneNotice)
        .belloLocaleTypography()
        // The interface language, above every stage, the privacy cover and the lock screen: sheets, alerts, menus and
        // full-screen covers inherit it, and a change re-renders what is open without losing its place.
        .environment(\.locale, language.locale)
        .environment(\.layoutDirection, language.layoutDirection)
        .disablesAnimationsForUITests().appAppearance(defaults: dependencies.defaults)
        .task {
            dependencies.sync.startListening() // the iPhone's iCloud account, whoever is signed in (D102)
            #if DEBUG
            await UITestSeeding.seedIfRequested(dependencies, options: LaunchOptions.current)
            #endif
            await model.start()
            #if DEBUG
            SessionUITestSeeding.afterStart(dependencies, options: LaunchOptions.current)
            #endif
            await subscription.start()
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .background:
                // Nothing appears minutes later over another screen, and no Undo outlives its moment.
                toasts.clear()
                model.sceneDidLeave()
                // A lock she walks away from lets the screens under it go (SEC-2, docs/06 section 4.4).
                keepsAppUnderLock = RootGate.appWasOpen(leavingWhile: model.stage, before: keepsAppUnderLock)
            case .active:
                model.sceneDidReturn()
                // A period may have ended (or renewed) while the app was away: the plan is read again (D59).
                Task { await subscription.refreshState() }
            default: break
            }
        }
        .onChange(of: subscription.hasActivePlan) {
            // A plan bought, restored, renewed or ended changes who must wait online (D61); the count is read again.
            if model.stage == .app { Task { await registration.refreshUsage() } }
        }
        .onChange(of: model.stage) { old, stage in
            // A lock, a sign-out or the setup finishing: a toast never crosses from one stage to the next.
            toasts.clear()
            keepsAppUnderLock = RootGate.appWasOpen(after: stage, before: keepsAppUnderLock)
            // S67: the other workspace was erased and the setup replaced it; the setup alone would not say why.
            if old == .otherWorkspace, stage == .setup { toasts.show(OtherWorkspaceViewModel.erasedToast) }
            // E11: the setup finished, but her WhatsApp number or address did not reach Booking page; Open goes there.
            if stage == .app, model.takeBookingSetupNotice() {
                toasts.show(.bookingSetupNotSaved, action: ToastAction(.open) { [navigation] in
                    navigation.selection = .more
                    navigation.morePath = [.bookingPage]
                })
            }
            // Her hours, policies and messages leave memory when the app locks or she signs out; her page keeps
            // publishing only while the app is open and unlocked.
            if stage == .app, let userID = session.user?.id {
                publishing.start(userID: userID)
                // Her week, read again after the lock cleared it: Alerts and the send queue's notices plan with it, and
                // opened straight on Alerts nothing else read it, so the queue used the starter Monday-to-Friday week
                // (a Saturday no-show waited for Monday; SendQueueUITests, Sunday 2026-12-06).
                Task {
                    try? await bookingSetup.load(timeZoneID: profile.profile?.timeZoneID ?? TimeZone.current.identifier)
                }
                Task { await dependencies.inbox.clearSkippedManualBookings() }
                // The inbox follows the unlocked session: bookings first (the mailbox matches forms to them).
                bookingSync.startListening(userId: userID)
                mailbox.startListening(userId: userID)
                push.startListening(userId: userID)
                // The count and the plan as they are now, sent to the booking server with each session (D61).
                Task { await registration.refreshUsage() }
                // Her notification choices, so the server's pushes follow them (SET-02).
                dependencies.notificationSettings.sendToServer()
                followUpQueue.start(userID: userID)
                sendQueue.start(userID: userID)
                timeZoneNotice.start(userID: userID)
                Task { await options.reload(); await dependencies.inbox.loadForms() }
            } else if stage != .app {
                followUpQueue.stop()
                sendQueue.stop()
                timeZoneNotice.stop()
                options.clear()
                bookingSetup.clear()
                publishing.clear()
                agendaDigest.stopListening()
                notifications.stopListening()
                calendar.stopListening()
                push.stopListening()
                mailbox.stopListening()
                bookingSync.stopListening()
                dependencies.inbox.clearLinks()
            }
            // Nothing of hers stays scheduled once she signs out (a lock only pauses the observation).
            if stage.isSignedOut {
                dependencies.forms.clear()
                navigation.reset()
                NotificationTapService.shared.clear()
                Task { await notifications.removeAll() }
                // Her visits leave the iPhone's calendar too; the switch is a device preference and stays.
                Task { await calendar.removeMirror() }
            }
        }
        .onChange(of: session.user?.id) { previous, current in
            dependencies.signedInUserDidChange(from: previous, to: current)
        }
        .onChange(of: scenePhase) { _, phase in
            // Coming back to the foreground: what arrived while the app was away.
            if phase == .active, model.stage == .app {
                // She may have landed in another zone, or changed it in Settings, while the app was away.
                timeZoneNotice.refreshPhoneZone()
                bookingSync.syncNow()
                mailbox.syncNow()
                // Links and answers her other iPhone made or reviewed, and links that ended meanwhile.
                Task { await dependencies.inbox.loadForms() }
            }
        }
        .onChange(of: language.localization) {
            // What she reads outside the app follows too: the local notifications and the pushes the server writes.
            Task { await notifications.reschedule() }
            push.interfaceLanguageDidChange()
        }
        .onChange(of: appLock.isLocked) { wasLocked, isLocked in
            if wasLocked && !isLocked { Task { await model.didUnlock() } }
        }
    }
}

// MARK: - Stages

extension RootView {
    @ViewBuilder
    private var content: some View {
        #if DEBUG
        if LaunchOptions.current.showsDesignCatalog {
            DesignCatalogView(options: LaunchOptions.current) { ToastCatalogDemo.show($0, on: toasts) }
        } else {
            stage
        }
        #else
        stage
        #endif
    }

    @ViewBuilder
    private var stage: some View {
        if !vault.isAvailable {
            // Try again (ENTRY-08): once the store opens, the launch path runs again so her profile loads from it.
            StorageUnavailableView {
                guard vault.reopen() else { return false }
                await model.start()
                return true
            }
        } else if showsApp {
            // A lock while the app is open covers it, sheets included, and keeps it as it was (WCAG 2.2.5): one
            // branch for both stages, so the app is not built again on unlock. A cold launch has no app to keep and
            // shows Locked as its own stage below.
            app.lockCover(isPresented: model.stage == .locked) { lockedOverApp }
        } else {
            switch model.stage {
            case .loading:
                Palette.bg.ignoresSafeArea()
            case .welcome:
                WelcomeView(
                    session: session, onSignedIn: { await model.didSignIn() }, onUsePhone: { model.choose(.create) }
                )
                .belloSheet(isPresented: deletionDonePresented) {
                    if let outcome = account.completedDeletion {
                        AccountDeletedSheet(outcome: outcome, onDone: account.acknowledgeDeletion)
                    }
                }
            case .signIn(let mode):
                SignInView(
                    mode: mode, session: session, regions: regions, initialRegion: initialRegion, toasts: toasts,
                    onSignedIn: { await model.didSignIn() }, onBack: model.backToWelcome,
                    onSwitchMode: { model.choose(mode == .create ? .existing : .create) }
                )
            case .setup:
                SetupView(
                    profile: profile, regions: regions, suggestedName: session.user?.displayName,
                    progress: setupProgress, bookingSetup: bookingSetup, signInPhone: session.user?.phoneE164,
                    signInMethod: session.user?.method,
                    accountCheck: { [publishing] in await publishing.setupAccount(countryCode: $0, locale: $1) },
                    slugCheck: { [publishing] in try await publishing.repository.isSlugAvailable($0) },
                    toasts: toasts, iCloudSync: { [sync = dependencies.sync] in sync.status.syncsWithAccount },
                    onBookingSetupNotSaved: model.noteBookingSetupNotSaved, onFinished: model.didFinishSetup,
                    onExit: { model.signOut() }
                )
            case .locked:
                LockedView(onSignOut: { model.signOut() })
            case .otherWorkspace:
                OtherWorkspaceView(
                    account: account, onUseAnotherAppleID: { model.signOut() },
                    onErased: { await model.didEraseOtherWorkspace() }
                )
            case .app:
                app
            }
        }
    }

    private var showsApp: Bool {
        RootGate.showsApp(stage: model.stage, appWasOpen: keepsAppUnderLock)
    }

    /// The Locked screen in the cover's own window: the environment of this tree does not reach it, so it gets what
    /// it reads, its own toast host and the same language, type and test settings.
    private var lockedOverApp: some View {
        LockedView(onSignOut: { model.signOut() })
            .toastHost()
            .environment(toasts).environment(appLock).environment(recoveryKey).environment(bookingSync)
            .environment(session).environment(\.scenePhase, scenePhase)
            .belloLocaleTypography()
            .environment(\.locale, language.locale)
            .environment(\.layoutDirection, language.layoutDirection)
            .disablesAnimationsForUITests().appAppearance(defaults: dependencies.defaults)
    }

    @ViewBuilder
    private var app: some View {
        #if DEBUG
        if let route = LaunchOptions.current.route {
            DebugRouteView(route: route)
        } else {
            mainView
        }
        #else
        mainView
        #endif
    }

    /// Built again when the interface language changes, so the parts iOS draws from SwiftUI (navigation titles, tab
    /// names, toolbars) change with the content; `MainNavigation` keeps the tab and the More stack, so she stays where
    /// she was.
    private var mainView: some View {
        MainView(onSignOut: { model.signOut() })
            .id(language.localization)
            .belloSheet(isPresented: expiryPromptPresented) {
                SessionExpiredSheet(session: session, toasts: toasts, onNotNow: session.dismissExpiryPrompt)
            }
    }

    /// "Sign in again" over the app when the server ended the session (ENTRY-ACCOUNT-10).
    private var expiryPromptPresented: Binding<Bool> {
        Binding(
            get: { session.showsExpiryPrompt },
            set: { if !$0 && session.showsExpiryPrompt { session.dismissExpiryPrompt() } }
        )
    }

    /// The done screen of a deleted account, over Welcome once the session has ended (ENTRY-ACCOUNT-09).
    private var deletionDonePresented: Binding<Bool> {
        Binding(get: { account.completedDeletion != nil }, set: { if !$0 { account.acknowledgeDeletion() } })
    }

    /// Her setup resumes where she left it after a relaunch (per user, in the app's defaults).
    private var setupProgress: OnboardingProgressStore? {
        session.user.map { OnboardingProgressStore(defaults: dependencies.defaults, userID: $0.id) }
    }

    private var initialRegion: RegionPreset {
        let locale = Locale.current
        return regions.preset(
            deviceRegion: locale.region?.identifier, languageCode: locale.language.languageCode?.identifier
        )
    }
}

#Preview { RootView() }
