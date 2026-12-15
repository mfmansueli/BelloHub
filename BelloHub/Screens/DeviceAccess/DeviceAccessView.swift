//
//  DeviceAccessView.swift
//  BelloHub
//

import SwiftUI

/// K4, K5, K20: a signed-in iPhone without her vault key (it replaces Locked's "No key on this iPhone"). It asks her
/// other device for the key and shows the number to compare once that device opened the request: never a field, the
/// digits are only checked. If iCloud Keychain brings the key first, it opens by itself. The way out is always here:
/// the recovery key (K14), "I don't have another device" (K22) and Sign out. While it asks, the two-iPhones picture
/// sits over a centered title, the number is in its card and the waiting line turns a spinner (FD-41).
struct DeviceAccessView: View {
    let onSignOut: () -> Void

    @Environment(DeviceApprovalService.self) private var devices
    @Environment(\.locale) private var locale
    @State private var usesRecoveryKey = false
    @State private var showsNoKey = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    content
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .safeAreaInset(edge: .bottom) { if showsWaysOut { waysOut } }
            .background(Palette.bg)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: onSignOut) { Text("deviceAccess.signOut") }
                        .accessibilityIdentifier("deviceAccess.signOutButton")
                }
            }
            .navigationDestination(isPresented: $showsNoKey) { NoKeyView(onSignOut: onSignOut) }
        }
        .task { devices.startAsking() }
        .belloSheet(isPresented: $usesRecoveryKey) { RecoveryKeyEntrySheet() }
    }

    // MARK: - Phases

    @ViewBuilder
    private var content: some View {
        switch devices.askPhase {
        case .idle, .starting, .waitingForJoin, .failed, .rateLimited:
            asking(number: nil)
        case .comparing(let number, _):
            asking(number: number)
        case .approved(let model):
            approved(model)
        case .expired(let number):
            expired(number)
        case .notHers:
            NoKeyContent(onSignOut: onSignOut, onLookAgain: devices.startAsking)
        }
    }

    private func asking(number: String?) -> some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            TwoPhonesPicture()
            header(
                title: Text("deviceAccess.approve.title"),
                message: Text(verbatim: askMessage(hasNumber: number != nil)), centered: true
            )
            if let number {
                ApprovalNumberCard(number: number) { Text("deviceAccess.approve.numberHint") }
            }
            statusLine
            FooterNote(text: "deviceAccess.approve.keychainNote", icon: .cloud)
                .accessibilityIdentifier("deviceAccess.keychainNote")
        }
    }

    @ViewBuilder
    private var statusLine: some View {
        switch devices.askPhase {
        case .waitingForJoin(let expiresAt):
            waitingLine(key: "deviceAccess.approve.waitingForOther", expiresAt: expiresAt)
        case .comparing(_, let expiresAt):
            waitingLine(key: "deviceAccess.approve.waiting", expiresAt: expiresAt)
        case .rateLimited(let seconds):
            Text(verbatim: rateLimitedLine(seconds)).font(Typography.callout).foregroundStyle(Palette.coralText)
                .accessibilityIdentifier("deviceAccess.rateLimited")
        case .failed:
            ActionLine(
                text: Text("formSend.error.offline"), tone: .attention, actionTitle: Text("toast.action.tryAgain"),
                identifier: "deviceAccess.failed", action: devices.startAsking
            )
        default:
            ProgressView().accessibilityIdentifier("deviceAccess.starting")
        }
    }

    private func waitingLine(key: String, expiresAt: Date) -> some View {
        TimelineView(.periodic(from: .now, by: 15)) { context in
            let minutes = KeyRequestTiming.minutesLeft(until: expiresAt, now: context.date)
            HStack(spacing: Spacing.sm) {
                // Something is happening on the other iPhone: the spinner says so without words (K4).
                ProgressView().controlSize(.small)
                Text(verbatim: waitingText(key: key, minutes: minutes))
                    .font(Typography.callout).foregroundStyle(Palette.ink2)
            }
            .frame(maxWidth: .infinity)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("deviceAccess.waiting")
    }

    private func approved(_ model: String?) -> some View {
        header(
            title: Text(verbatim: LocalizedStringResource(
                "deviceAccess.approved.title",
                defaultValue: "Approved on your \(model ?? DeviceModelName.name(for: nil))"
            ).resolved(in: locale)),
            message: Text("deviceAccess.approved.message")
        )
        .accessibilityIdentifier("deviceAccess.approved")
    }

    private func expired(_ number: String?) -> some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            TwoPhonesPicture(isWaiting: false)
            header(
                title: Text("deviceAccess.expired.title"), message: Text("deviceAccess.expired.message"), centered: true
            )
            if let number {
                ApprovalNumberCard(number: number, isExpired: true) {
                    StatusChip(text: Text("deviceAccess.expired.badge"), style: StatusPalette.pending)
                }
            }
            Button(action: devices.startAsking) {
                Text(number == nil ? "deviceAccess.expired.askAgain" : "deviceAccess.expired.newNumber")
            }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("deviceAccess.newNumberButton")
        }
    }

    /// Centered under the two-iPhones picture (K4, K20); leading on the approved screen.
    private func header(title: Text, message: Text, centered: Bool = false) -> some View {
        VStack(alignment: centered ? .center : .leading, spacing: Spacing.sm) {
            title.font(Typography.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("deviceAccess.title")
            message.font(Typography.body).foregroundStyle(Palette.ink2)
        }
        .multilineTextAlignment(centered ? .center : .leading)
        .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
    }

    // MARK: - Ways out

    private var showsWaysOut: Bool {
        switch devices.askPhase {
        case .approved, .notHers: false
        default: true
        }
    }

    private var waysOut: some View {
        VStack(spacing: Spacing.sm) {
            Button { usesRecoveryKey = true } label: { Text("deviceAccess.approve.useRecoveryKey") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("deviceAccess.recoveryKeyButton")
            Button { showsNoKey = true } label: { Text("deviceAccess.approve.noOtherDevice") }
                .buttonStyle(.belloTertiary)
                .accessibilityIdentifier("deviceAccess.noOtherDeviceButton")
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.bottom, Spacing.md)
        .background(Palette.bg)
    }

    // MARK: - Words

    /// "Open Bello Hub on your iPhone 15 Pro or iPhone 13. …": her other devices from the server's list.
    private func askMessage(hasNumber: Bool) -> String {
        let names = DeviceModelName.list(devices.otherDevices.map(\.name), locale: locale)
        let list = names.isEmpty ? DeviceModelName.name(for: nil) : names
        let resource = hasNumber
            ? LocalizedStringResource(
                "deviceAccess.approve.message",
                defaultValue: "Open Bello Hub on your \(list). You'll see a request with this number."
            )
            : LocalizedStringResource(
                "deviceAccess.approve.openOther",
                defaultValue: "Open Bello Hub on your \(list). The same number will appear on both screens."
            )
        return resource.resolved(in: locale)
    }

    private func waitingText(key: String, minutes: Int) -> String {
        let resource = key == "deviceAccess.approve.waiting"
            ? LocalizedStringResource(
                "deviceAccess.approve.waiting", defaultValue: "Waiting for approval · expires in \(minutes) min"
            )
            : LocalizedStringResource(
                "deviceAccess.approve.waitingForOther",
                defaultValue: "Waiting for your other device · expires in \(minutes) min"
            )
        return resource.resolved(in: locale)
    }

    private func rateLimitedLine(_ seconds: Int?) -> String {
        let wait = Duration.seconds(max(60, seconds ?? 3600))
            .formatted(.units(allowed: [.hours, .minutes], width: .wide).locale(locale))
        return LocalizedStringResource(
            "deviceAccess.rateLimited", defaultValue: "Too many requests for now. Try again in \(wait)."
        ).resolved(in: locale)
    }
}

#if DEBUG
#Preview {
    let keys = KeyManager()
    DeviceAccessView(onSignOut: {})
        .environment(DeviceApprovalService(
            repository: UITestDeviceApprovalRepository(scenario: "newDevice", seed: AppDependencies.uiTestSeed,
                                                       thisDeviceID: "00000000-0000-4000-8000-0000000000b1"),
            secrets: InMemoryDeviceSecretStore(), keys: keys
        ))
        .environment(AppLockService(keyManager: keys))
}
#endif
