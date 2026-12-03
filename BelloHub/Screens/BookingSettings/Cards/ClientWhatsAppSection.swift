//
//  ClientWhatsAppSection.swift
//  BelloHub
//

import SwiftUI

/// "How clients reach you" on the booking page settings: one row to "WhatsApp for clients" (D62-1), saying which number
/// every "write to her" button of the page opens, or that none is shown.
struct ClientWhatsAppSection: View {
    let viewModel: BookingSettingsViewModel
    /// Her sign-in phone: the number until she chooses another.
    let signInPhone: String?

    var body: some View {
        SettingsSection(title: "clientWhatsApp.section") {
            ListCard(dividerInset: 72) {
                NavigationLink {
                    ClientWhatsAppView(
                        editor: viewModel.editor, regionCode: viewModel.regionCode, signInPhone: signInPhone,
                        toasts: viewModel.toasts
                    )
                } label: {
                    SettingsRow(
                        icon: .chat, area: .messages, title: Text("clientWhatsApp.title"), subtitle: subtitle,
                        showsChevron: true
                    )
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("bookingSettings.whatsAppRow")
            }
        }
    }

    private var subtitle: Text {
        guard let number = ClientWhatsApp.published(
            stored: viewModel.setup.clientWhatsAppE164, signInPhone: signInPhone
        ) else { return Text("clientWhatsApp.row.none") }
        let shown = (try? RegionCatalog.loadBundled()).map { PhoneFormatter(catalog: $0).international(number) }
        return Text(verbatim: shown ?? number)
    }
}
