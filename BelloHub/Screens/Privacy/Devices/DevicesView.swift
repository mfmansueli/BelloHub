//
//  DevicesView.swift
//  BelloHub
//

import SwiftUI

/// K16 and K19: her devices, from the server (one row per app install, D345), this iPhone first. Swipe or the detail
/// removes one (K18 confirms); the list then says so in a short notice. Below, the recovery key and "save it again".
struct DevicesView: View {
    @Environment(DeviceApprovalService.self) private var devices
    @Environment(RecoveryKeyManager.self) private var recoveryKey
    @Environment(ProfileService.self) private var profile
    @Environment(ToastService.self) private var toasts
    @Environment(\.locale) private var locale
    @State private var removing: AccountDevice?
    @State private var offersKey = false

    var body: some View {
        List {
            Section {
                Text("devices.header").font(Typography.callout).foregroundStyle(Palette.ink2)
                    .listRowBackground(Color.clear)
            }
            Section {
                if devices.devices.isEmpty && devices.isLoadingDevices {
                    ProgressView().frame(maxWidth: .infinity)
                } else if devices.devicesFailed && devices.devices.isEmpty {
                    ActionLine(
                        text: Text("formSend.error.offline"), tone: .attention,
                        actionTitle: Text("toast.action.tryAgain"), identifier: "devices.failed",
                        action: { Task { await devices.loadDevices() } }
                    )
                }
                ForEach(devices.devices) { device in
                    NavigationLink(value: MoreRoute.device(device)) {
                        DeviceRow(device: device, isThis: isThis(device))
                    }
                        .accessibilityIdentifier("devices.row.\(device.deviceId)")
                        // The swipe's twin for VoiceOver and Voice Control (the detail's Remove is one level deeper).
                        .accessibilityActions {
                            if !isThis(device) {
                                Button { removing = device } label: { Text("devices.remove") }
                            }
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            if !isThis(device) {
                                Button(role: .destructive) { removing = device } label: { Text("devices.remove") }
                                    .accessibilityIdentifier("devices.removeAction")
                            }
                        }
                }
            } header: {
                Text("devices.list.header")
            }
            Section {
                Button { offersKey = true } label: {
                    SettingsRow(
                        icon: .key, area: .rest, title: Text("recoveryKey.row"),
                        subtitle: Text(verbatim: keyDetail),
                        showsChevron: true
                    )
                }
                .listRowInsets(EdgeInsets())
                .accessibilityIdentifier("devices.recoveryKeyRow")
            } footer: {
                Text("recoveryKey.saveAgain")
            }
        }
        .scrollContentBackground(.hidden)
        .listSectionSpacing(Spacing.sm)
        .contentMargins(.top, 0, for: .scrollContent)
        .screenMist()
        .navigationTitle(Text("devices.title"))
        .navigationBarTitleDisplayMode(.inline)
        .task { await devices.loadDevices() }
        .refreshable { await devices.loadDevices() }
        .anchoredConfirmation(
            Text(verbatim: confirmTitle),
            isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } })
        ) {
            Button(role: .destructive) { Task { await remove() } } label: { Text("devices.remove.confirm.action") }
                .accessibilityIdentifier("devices.confirmRemoveButton")
            Button(role: .cancel) { removing = nil } label: { Text("common.cancel") }
        } message: {
            Text("devices.remove.confirm.message")
        }
        .belloSheet(isPresented: $offersKey) {
            RecoveryKeyOfferSheet(businessName: profile.profile?.businessName ?? "")
        }
    }

    private func isThis(_ device: AccountDevice) -> Bool { device.deviceId == devices.thisDeviceID }

    private var keyDetail: String { RecoveryKeyRowText.detail(savedAt: recoveryKey.savedAt, locale: locale) }

    private var confirmTitle: String {
        let name = removing?.name ?? ""
        return LocalizedStringResource("devices.remove.confirm.title", defaultValue: "Remove \(name)?")
            .resolved(in: locale)
    }

    private func remove() async {
        guard let device = removing else { return }
        removing = nil
        if await devices.remove(device) {
            toasts.show(LocalizedStringResource("devices.removed", defaultValue: "\(device.name) removed")
                .resolved(in: locale))
        } else {
            toasts.show(String(localized: "formSend.error.offline"), kind: .problem)
        }
    }
}
