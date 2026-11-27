//
//  WorkplaceRowSection.swift
//  BelloHub
//

import SwiftUI

/// "Where you work" on the booking page settings: one row to the address screen, saying what is saved and who sees it.
struct WorkplaceRowSection: View {
    let viewModel: BookingSettingsViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        SettingsSection(title: "workplace.section.title") {
            ListCard(dividerInset: 72) {
                NavigationLink {
                    WorkplaceView(
                        editor: viewModel.editor, businessRegion: viewModel.regionCode, toasts: viewModel.toasts
                    )
                } label: {
                    MoreRow(
                        icon: .mapPin, tint: .rose, title: Text("workplace.row.title"),
                        subtitle: subtitle, showsChevron: true
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("bookingSettings.workplaceRow")
            }
        }
    }

    private var subtitle: Text {
        guard let summary = viewModel.locationSummary, let location = viewModel.setup.location else {
            return Text("workplace.row.none")
        }
        let who = String(localized: location.visibility.title.localized(in: locale))
        return Text(verbatim: "\(summary) · \(who)")
    }
}
