//
//  WorkplaceRowSection.swift
//  BelloHub
//

import SwiftUI

/// "Where you see clients" on the booking page settings (D115): one row to its screen, saying what is saved (the
/// address with who sees it, the area she covers, or both, by her mode).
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
                    SettingsRow(
                        icon: .mapPin, area: .agenda, title: Text("workplace.where.title"),
                        subtitle: subtitle, showsChevron: true
                    )
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("bookingSettings.workplaceRow")
            }
        }
    }

    private var subtitle: Text {
        let setup = viewModel.setup
        guard let summary = setup.placeSummary else { return Text("workplace.row.none") }
        guard setup.resolvedWorkplaceMode.hasPlace, let location = setup.location else {
            return Text(verbatim: summary)
        }
        let who = String(localized: location.visibility.title.localized(in: locale))
        return Text(spoken: "\(summary) · \(who)", locale: locale)
    }
}
