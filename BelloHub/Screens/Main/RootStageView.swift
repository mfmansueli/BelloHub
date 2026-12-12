//
//  RootStageView.swift
//  BelloHub
//

import SwiftUI

/// The screen of each stage of the gate (`RootGate`): welcome, sign-in, setup, locked, the other workspace or the
/// app. `RootView` owns the Services and their lifecycle; this view only shows the stage, reading the Services from
/// the environment `RootView` sets.
struct RootStageView: View {
    let model: RootViewModel
    /// The app was open in this session, so a lock covers it instead of replacing it (`LockCoverPresenter`).
    let keepsAppUnderLock: Bool
    let regions: RegionCatalog
    let dependencies: AppDependencies

    @Environment(ToastService.self) private var toasts
    @Environment(SessionService.self) private var session
    @Environment(VaultService.self) private var vault
    @Environment(AccountService.self) private var account
    @Environment(ProfileService.self) private var profile
    @Environment(BookingSetupService.self) private var bookingSetup
    @Environment(PublishingService.self) private var publishing
    @Environment(AppLockService.self) private var appLock
    @Environment(BookingSyncService.self) private var bookingSync
    @Environment(InterfaceLanguageService.self) private var language
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        content
    }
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
        if !vault.isAvailable, !vault.isDropped {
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
                    onBookingSetupNotSaved: model.noteBookingSetupNotSaved,
                    onFinished: { Task { await model.didFinishSetup() } },
                    onExit: { model.signOut() }
                )
            case .locked:
                LockedView(onSignOut: { model.signOut() })
            case .otherWorkspace:
                OtherWorkspaceView(
                    account: account, onUseAnotherAppleID: { model.signOut() },
                    onErased: { await model.didEraseOtherWorkspace() }
                )
            case .deletedElsewhere:
                DeletedElsewhereView {
                    await model.leaveDeletedAccount(erase: { [account] in try await account.eraseDeletedAccount() })
                }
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
            .environment(toasts).environment(appLock).environment(bookingSync)
            .environment(session).environment(\.scenePhase, scenePhase)
            .environment(dependencies.devices).environment(dependencies.recoveryKey)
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

#if DEBUG
#Preview {
    RootView()
}
#endif
