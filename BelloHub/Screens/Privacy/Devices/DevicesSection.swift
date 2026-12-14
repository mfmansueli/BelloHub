//
//  DevicesSection.swift
//  BelloHub
//

import SwiftUI

/// K15: "Devices and key" in Privacy and security, right after the lock. The device list's names and count, and the
/// recovery key's state; each row opens its home (K16, or the offer K11). The tiles take the K15 board's colors (D358):
/// devices in the agenda blue, the key in the forms pink.
struct DevicesSection: View {
    @Environment(DeviceApprovalService.self) private var devices
    @Environment(RecoveryKeyManager.self) private var recoveryKey
    @Environment(ProfileService.self) private var profile
    @Environment(\.locale) private var locale
    @State private var offersKey = false

    var body: some View {
        SettingsSection(title: "devices.section") {
            ListCard(dividerInset: 72) {
                NavigationLink(value: MoreRoute.devices) {
                    SettingsRow(
                        icon: .iPhone, area: .agenda, title: Text("devices.row"),
                        subtitle: devices.devices.isEmpty ? nil : Text(spoken: names, locale: locale),
                        figure: devices.devices.isEmpty ? nil : "\(devices.devices.count)",
                        showsChevron: true
                    )
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("privacy.devicesRow")
                Button { offersKey = true } label: {
                    SettingsRow(
                        icon: .key, area: .forms, title: Text("recoveryKey.row"),
                        subtitle: Text(verbatim: keyDetail),
                        showsChevron: true
                    )
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("privacy.recoveryKeyRow")
            }
        }
        .task { await devices.loadDevices() }
        .belloSheet(isPresented: $offersKey) {
            RecoveryKeyOfferSheet(businessName: profile.profile?.businessName ?? "")
        }
    }

    private var keyDetail: String { RecoveryKeyRowText.detail(savedAt: recoveryKey.savedAt, locale: locale) }

    /// "iPhone 15 Pro, iPhone 17 Pro and iPhone 13".
    private var names: String {
        devices.devices.map(\.name).formatted(.list(type: .and).locale(locale))
    }
}
