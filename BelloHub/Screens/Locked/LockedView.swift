//
//  LockedView.swift
//  BelloHub
//

import SwiftUI

/// 1.11 Locked. Shown when the app opens cold or after the grace period: no client information is on screen. It
/// asks for Face ID by itself once, and again from the button. The passcode is the system's own fallback.
/// "Can't open it?" is the way out when nothing works (ENTRY-ACCOUNT-08): write to support, or sign out. Signing out
/// keeps every record on this iPhone, still sealed; nothing here erases anything.
struct LockedView: View {
    let onSignOut: () -> Void

    @Environment(AppLockService.self) private var lock
    @Environment(RecoveryKeyService.self) private var recoveryKey: RecoveryKeyService?
    @Environment(ToastService.self) private var toasts
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.isLaunchOpening) private var isLaunchOpening
    @Environment(\.openURL) private var openURL
    @Environment(BookingSyncService.self) private var bookingSync: BookingSyncService?
    @Environment(SessionService.self) private var session: SessionService?
    @State private var didAutoPrompt = false
    @State private var showsRestore = false
    @State private var showsWayOut = false
    @State private var confirmsOtherKey = false

    var body: some View {
        // A scroll view with a minimum height of the screen: the spacers still push the button to the bottom, and
        // at the largest text sizes everything stays reachable instead of running off the screen.
        GeometryReader { proxy in
            ScrollView {
                content.frame(minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Palette.bg)
        .belloSheet(isPresented: $showsRestore) {
            if let recoveryKey {
                RestoreKeySheet(service: recoveryKey) {
                    showsRestore = false
                    Task { await lock.unlock() }
                }
            }
        }
        .task(id: canPrompt) {
            guard canPrompt, !didAutoPrompt else { return }
            didAutoPrompt = true
            await lock.unlock()
        }
    }

    /// One automatic prompt per appearance, only while the app is in front (the system sheet cannot show over an app
    /// that is going to the background) and after the animated icon of a cold launch, never over it (D165).
    private var canPrompt: Bool { scenePhase == .active && !isLaunchOpening }

    private var content: some View {
        VStack(spacing: Spacing.lg) {
            Spacer(minLength: Spacing.xl)
            lockSeal
            VStack(spacing: Spacing.sm) {
                Text("locked.title").font(Typography.title).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("locked.title")
                ScreenIntro("locked.subtitle")
                    .multilineTextAlignment(.center)
            }
            if let failure = lock.failure { failureNotice(failure) }
            if lock.failure?.needsKey == true, recoveryKey != nil {
                // The key normally arrives with her iCloud Keychain (D63), so Unlock (which reads it again) stays the
                // main action; the 12 words of 7.9 are the secondary way for an iPhone that cannot get it from there.
                FooterNote(text: "locked.noWords", icon: .lock)
                    .accessibilityIdentifier("locked.noWords")
                Button { showsRestore = true } label: { Text("locked.restoreKey") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("locked.restoreKeyButton")
            }
            if lock.failure == .keyMismatch { continueWithThisKey }
            Spacer(minLength: Spacing.xl)
            actions
        }
        .padding(.horizontal, Spacing.gutter)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Parts

    /// D201: the way on without the other key's 12 words, so a lost key never shuts her out of a working iPhone. Its
    /// records stay sealed in the vault (nothing is erased); a native confirmation says what that means first.
    private var continueWithThisKey: some View {
        Button { confirmsOtherKey = true } label: { Text("locked.keyMismatch.continue") }
            .buttonStyle(.belloTertiary)
            .disabled(lock.isAuthenticating)
            .accessibilityIdentifier("locked.keyMismatch.continueButton")
            .anchoredConfirmation(Text("locked.keyMismatch.confirm.title"), isPresented: $confirmsOtherKey) {
                Button { Task { await lock.openKeepingSealedRecords() } } label: {
                    Text("locked.keyMismatch.confirm.action")
                }
                .accessibilityIdentifier("locked.keyMismatch.confirmButton")
                Button(role: .cancel) {} label: { Text("common.cancel") }
            } message: {
                Text("locked.keyMismatch.confirm.message")
            }
    }

    private var lockSeal: some View {
        Image(icon: .lock)
            .iconFont(34)
            .foregroundStyle(Palette.peachText)
            .iconFrame(76)
            .background(Palette.peachWash, in: Circle())
            .accessibilityHidden(true)
    }

    private var biometryIcon: Icon {
        switch lock.biometryKind {
        case .faceID: .faceID
        case .touchID: .touchID
        case .opticID: .opticID
        case .passcodeOnly: .lock
        }
    }

    private var actions: some View {
        VStack(spacing: Spacing.sm) {
            Button { Task { await lock.unlock() } } label: {
                HStack(spacing: Spacing.sm) {
                    if lock.biometryKind != .passcodeOnly {
                        Image(icon: biometryIcon).accessibilityHidden(true)
                    }
                    Text(unlockTitle)
                }
            }
            .buttonStyle(.belloPrimary)
            .disabled(lock.isAuthenticating)
            .accessibilityIdentifier("locked.unlockButton")
            // No "Use passcode" button (ENTRY-06): it ran the same unlock as the one above, and the system's own
            // Face ID sheet already offers the passcode after a face that does not match (deviceOwnerAuthentication).
            Button { showsWayOut = true } label: { Text("locked.help.button") }
                .buttonStyle(.belloTertiary)
                .disabled(lock.isAuthenticating)
                .accessibilityIdentifier("locked.helpButton")
                .anchoredConfirmation(Text("locked.help.title"), isPresented: $showsWayOut) {
                    Button(action: writeToSupport) { Text("help.contact") }
                        .accessibilityIdentifier("locked.help.contactButton")
                    Button(role: .destructive, action: onSignOut) { Text("more.signOut") }
                        .accessibilityIdentifier("locked.help.signOutButton")
                    Button(role: .cancel) {} label: { Text("common.cancel") }
                } message: {
                    Text(verbatim: SignOutWarning.message(
                        String(interface: LocalizedStringResource(
                            "locked.help.message",
                            defaultValue: """
                                Signing out keeps your records on this iPhone, still protected. \
                                For help, write to \(SupportContact.email).
                                """
                        )),
                        unsentChanges: unsentChanges
                    ))
                }
        }
        .padding(.bottom, Spacing.md)
    }

    private var unlockTitle: LocalizedStringKey {
        switch lock.biometryKind {
        case .faceID: "locked.unlock.faceID"
        case .touchID: "locked.unlock.touchID"
        case .opticID: "locked.unlock.opticID"
        case .passcodeOnly: "locked.unlock.passcode"
        }
    }

    /// Her changes still waiting for the server, which signing out deletes (toasts.md E16).
    private var unsentChanges: Int {
        guard let bookingSync, let userID = session?.user?.id else { return 0 }
        return bookingSync.unsentChangeCount(userID: userID)
    }

    /// Without a mail app nothing used to happen (toasts.md S65); now she is told, and the dialog's message still
    /// carries the address to write to from anywhere.
    private func writeToSupport() {
        let subject = String(interface: LocalizedStringResource("help.mail.supportSubject"))
        guard let url = SupportContact.mailURL(subject: subject) else {
            showMailFailed()
            return
        }
        openURL(url) { accepted in
            if !accepted { showMailFailed() }
        }
    }

    private func showMailFailed() {
        toasts.show(SupportContact.mailFailedText, kind: .problem)
    }

    /// A missing or wrong key blocks the way in (a card); a face not recognized only asks her to try again (a line,
    /// D125).
    @ViewBuilder
    private func failureNotice(_ failure: UnlockFailure) -> some View {
        switch failure {
        case .keyMissing:
            InlineNotice(
                style: .warning, title: "locked.error.keyMissing.title", message: "locked.error.keyMissing.message"
            )
            .accessibilityIdentifier("locked.error")
        case .keyMismatch:
            InlineNotice(
                style: .warning, title: "locked.error.keyMismatch.title", message: "locked.error.keyMismatch.message"
            )
            .accessibilityIdentifier("locked.error.keyMismatch")
        case .notRecognized:
            StatusLine(
                title: Text("locked.error.notRecognized.title"), text: Text("locked.error.notRecognized.message"),
                icon: .info
            )
            .accessibilityIdentifier("locked.error")
        }
    }
}

#Preview {
    let keys = KeyManager()
    LockedView(onSignOut: {})
        .environment(AppLockService(keyManager: keys))
        .environment(RecoveryKeyService(keyManager: keys))
        .environment(ToastService())
}
