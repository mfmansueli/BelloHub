//
//  PagePhotoSection.swift
//  BelloHub
//

import SwiftUI

/// "Your photo" on the booking page settings (WEB-1, D109): one switch that puts the photo in her own avatar next to
/// her name on the booking page, on by default. The photo itself is set from her avatar (Quick access, Account), so
/// this screen only says whether the page shows it.
struct PagePhotoSection: View {
    let viewModel: BookingSettingsViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        SettingsSection(title: "bookingSettings.photo.section") {
            ListCard(dividerInset: Spacing.md) {
                ToggleRow(
                    title: text("bookingSettings.photo.title"),
                    subtitle: text("bookingSettings.photo.subtitle"),
                    isOn: Binding(get: { viewModel.setup.page.showsPhoto }, set: viewModel.setShowsPhoto),
                    identifier: "bookingSettings.photoSwitch"
                )
            }
        }
    }

    private func text(_ key: String.LocalizationValue) -> String {
        String(localized: LocalizedStringResource(key, locale: locale))
    }
}
