//
//  DeviceRow.swift
//  BelloHub
//

import SwiftUI

/// One device on K16: its model and, under it, "This iPhone" or when it was last used.
struct DeviceRow: View {
    let device: AccountDevice
    let isThis: Bool

    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(icon: .iPhone).iconFont(20).foregroundStyle(Palette.ink2).iconFrame(36)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(verbatim: device.name).font(Typography.body).foregroundStyle(Palette.ink)
                Text(spoken: detail, locale: locale).font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var detail: String {
        if isThis { return LocalizedStringResource("devices.thisDevice").resolved(in: locale) }
        return DeviceRowText.lastUsed(device.lastSeenAt, locale: locale)
    }
}
