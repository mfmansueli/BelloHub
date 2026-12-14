//
//  DeviceDetailView.swift
//  BelloHub
//

import SwiftUI

/// K17 and K18: one of her devices. When it joined, Find My for a lost one (Apple locks or erases the device itself)
/// and Remove, which the native confirmation explains first (D342). This iPhone cannot remove itself here. The device
/// sits in its circle over a centered name, Find My has its own tile and the footnote its info mark (K17, FD-42).
struct DeviceDetailView: View {
    let device: AccountDevice

    @Environment(DeviceApprovalService.self) private var devices
    @Environment(ToastService.self) private var toasts
    @Environment(\.locale) private var locale
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    @State private var confirms = false

    private static let findMy = URL(string: "findmy://")

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                VStack(spacing: Spacing.sm) {
                    Image(icon: .iPhone).font(Typography.title).foregroundStyle(AreaPalette.agendaIcon)
                        .frame(width: 72, height: 72)
                        .background(AreaPalette.agendaWash, in: Circle())
                        .accessibilityHidden(true)
                    Text(verbatim: device.name).font(Typography.title).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(spoken: DeviceRowText.lastUsed(device.lastSeenAt, locale: locale), locale: locale)
                        .font(Typography.callout).foregroundStyle(Palette.ink2)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                if let joined = device.firstSeenAt {
                    ListCard {
                        LabeledValueRow(
                            "devices.detail.joined",
                            verbatim: joined.formatted(.dateTime.day().month(.wide).year().locale(locale))
                        )
                    }
                }
                if !isThis {
                    SettingsSection(title: "devices.detail.lost") {
                        ListCard {
                            Button { if let url = Self.findMy { openURL(url) } } label: {
                                SettingsRow(icon: .mapPin, area: .messages, title: Text("devices.detail.findMy"),
                                            subtitle: Text("devices.detail.findMy.detail"), showsChevron: true)
                            }
                            .buttonStyle(.belloRow)
                            .accessibilityIdentifier("deviceDetail.findMyRow")
                        }
                    }
                    Button { confirms = true } label: { Text("devices.detail.remove") }
                        .buttonStyle(.belloDestructive)
                        .accessibilityIdentifier("deviceDetail.removeButton")
                        .anchoredConfirmation(Text(verbatim: confirmTitle), isPresented: $confirms) {
                            Button(role: .destructive) { Task { await remove() } } label: {
                                Text("devices.remove.confirm.action")
                            }
                            .accessibilityIdentifier("deviceDetail.confirmRemoveButton")
                            Button(role: .cancel) {} label: { Text("common.cancel") }
                        } message: {
                            Text("devices.remove.confirm.message")
                        }
                    FooterNote(text: "devices.detail.footer", icon: .info)
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .screenMist()
        .navigationBarTitleDisplayMode(.inline)
    }

    private var isThis: Bool { device.deviceId == devices.thisDeviceID }

    private var confirmTitle: String {
        LocalizedStringResource("devices.remove.confirm.title", defaultValue: "Remove \(device.name)?")
            .resolved(in: locale)
    }

    private func remove() async {
        if await devices.remove(device) {
            toasts.show(LocalizedStringResource("devices.removed", defaultValue: "\(device.name) removed")
                .resolved(in: locale))
            dismiss()
        } else {
            toasts.show(LocalizedStringResource("formSend.error.offline").resolved(in: locale), kind: .problem)
        }
    }
}
