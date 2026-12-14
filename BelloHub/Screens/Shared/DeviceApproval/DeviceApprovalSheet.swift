//
//  DeviceApprovalSheet.swift
//  BelloHub
//

import SwiftUI

/// K7-K10 on the device she already uses: a new device wants her key. The device's model and how it signed in come
/// from the request itself (never a name looked up in her list, checklist 4). The number shows only after this iPhone
/// joined and checked the new device's key against its commitment. One main action, Approve, after a fresh Face ID;
/// "It's not me" refuses and removes that device in one tap, no second question (D343).
struct DeviceApprovalSheet: View {
    @Environment(DeviceApprovalService.self) private var devices
    @Environment(AppLockService.self) private var lock
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                switch devices.step {
                case .approved: approved
                case .refused, .checkFailed: refused
                default: request
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .presentationDetents([.large])
        .onDisappear { devices.closeIncoming() }
    }

    private var model: String { DeviceModelName.name(for: devices.incoming?.model) }

    // MARK: - K7

    private var request: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            Text("deviceApproval.title").font(Typography.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("deviceApproval.title")
            ListCard {
                SettingsRow(
                    icon: .iPhone, area: .rest, title: Text(verbatim: model),
                    subtitle: Text(spoken: asked, locale: locale)
                )
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("deviceApproval.device")
            compareSection
            actions
            FooterNote(text: "deviceApproval.footer", icon: .lock)
        }
    }

    @ViewBuilder
    private var compareSection: some View {
        switch devices.step {
        case .review:
            Button { Task { await devices.join() } } label: { Text("deviceApproval.showNumber") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("deviceApproval.showNumberButton")
        case .joining:
            HStack(spacing: Spacing.sm) {
                ProgressView()
                Text("deviceApproval.gettingNumber").font(Typography.callout).foregroundStyle(Palette.ink2)
            }
            .accessibilityIdentifier("deviceApproval.gettingNumber")
        case .comparing(let number):
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("deviceApproval.compare").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                ApprovalNumberCard(number: number) { Text("deviceApproval.compare.hint") }
            }
        case .approving:
            ProgressView()
        case .answeredElsewhere:
            notice("inbox.answeredElsewhere", identifier: "deviceApproval.answeredElsewhere")
        case .expired:
            notice("deviceApproval.expired", identifier: "deviceApproval.expired")
        case .cannotApprove:
            notice("deviceApproval.cannotApprove", identifier: "deviceApproval.cannotApprove")
        case .failed:
            ActionLine(
                text: Text("formSend.error.offline"), tone: .attention, actionTitle: Text("toast.action.tryAgain"),
                identifier: "deviceApproval.failed", action: { Task { await devices.join() } }
            )
        default:
            EmptyView()
        }
    }

    private func notice(_ key: LocalizedStringKey, identifier: String) -> some View {
        Text(key).font(Typography.callout).foregroundStyle(Palette.ink2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityIdentifier(identifier)
    }

    private var actions: some View {
        VStack(spacing: Spacing.sm) {
            if case .comparing = devices.step {
                Button { Task { await devices.approve() } } label: {
                    Label { Text(approveTitle) } icon: { Image(icon: biometryIcon) }
                }
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier("deviceApproval.approveButton")
            }
            if devices.step != .expired {
                Button { Task { await devices.refuse() } } label: { Text("deviceApproval.notMe") }
                    .buttonStyle(.belloTertiary)
                    .disabled(devices.step == .approving)
                    .accessibilityIdentifier("deviceApproval.notMeButton")
            } else {
                Button { dismiss() } label: { Text("common.done") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("deviceApproval.doneButton")
            }
        }
    }

    // MARK: - K9, K10

    private var approved: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            SuccessSeal()
            Text(spoken: LocalizedStringResource("deviceApproval.approved.title", defaultValue: "\(model) approved"),
                 locale: locale)
                .font(Typography.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("deviceApproval.approved")
            Text("deviceApproval.approved.message").font(Typography.body).foregroundStyle(Palette.ink2)
            Button { dismiss() } label: { Text("common.done") }
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier("deviceApproval.doneButton")
        }
    }

    /// K10: the shield in its coral circle over centered words, and the calm note in its own card (FD-42).
    private var refused: some View {
        VStack(spacing: Spacing.lg) {
            Image(icon: .shield).font(Typography.title).foregroundStyle(Palette.coralText)
                .frame(width: 64, height: 64)
                .background(Palette.coralBg, in: Circle())
                .accessibilityHidden(true)
            VStack(spacing: Spacing.sm) {
                Text("deviceApproval.refused.title").font(Typography.title).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("deviceApproval.refused")
                if devices.step == .checkFailed {
                    Text("deviceApproval.checkFailed").font(Typography.body).foregroundStyle(Palette.ink2)
                        .accessibilityIdentifier("deviceApproval.checkFailed")
                } else {
                    Text(spoken: refusedMessage, locale: locale)
                        .font(Typography.body).foregroundStyle(Palette.ink2)
                }
            }
            .multilineTextAlignment(.center)
            if devices.step != .checkFailed {
                Text("deviceApproval.refused.note").font(Typography.callout).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            }
            VStack(spacing: Spacing.sm) {
                Button { dismiss() } label: { Text("common.done") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("deviceApproval.doneButton")
                Button(action: seeDevices) { Text("deviceApproval.refused.seeDevices") }
                    .buttonStyle(.belloTertiary)
                    .disabled(navigation == nil)
                    .accessibilityIdentifier("deviceApproval.seeDevicesButton")
            }
        }
    }

    private func seeDevices() {
        dismiss()
        navigation?.selection = .more
        navigation?.morePath = [.privacy, .devices]
    }

    // MARK: - Words

    private var refusedMessage: LocalizedStringResource {
        LocalizedStringResource(
            "deviceApproval.refused.message",
            defaultValue: """
            The \(model) didn't get your key and was removed from your account. No records were opened on it.
            """
        )
    }

    /// "Asked just now · signed in with Apple".
    private var asked: String {
        guard let request = devices.incoming else { return "" }
        let when = request.createdAt.formatted(.relative(presentation: .named).locale(locale))
        let how: LocalizedStringResource = switch request.signedInWith {
        case .apple: "deviceApproval.signedInWith.apple"
        case .phone: "deviceApproval.signedInWith.phone"
        case .other: "deviceApproval.signedInWith.other"
        }
        let howText = how.resolved(in: locale)
        return LocalizedStringResource("deviceApproval.asked", defaultValue: "Asked \(when) · \(howText)")
            .resolved(in: locale)
    }

    private var approveTitle: LocalizedStringKey {
        switch lock.biometryKind {
        case .faceID: "deviceApproval.approve"
        case .touchID: "deviceApproval.approve.touchID"
        case .opticID: "deviceApproval.approve.opticID"
        case .passcodeOnly: "deviceApproval.approve.passcode"
        }
    }

    private var biometryIcon: Icon {
        switch lock.biometryKind {
        case .faceID: .faceID
        case .touchID: .touchID
        case .opticID: .opticID
        case .passcodeOnly: .lock
        }
    }
}
