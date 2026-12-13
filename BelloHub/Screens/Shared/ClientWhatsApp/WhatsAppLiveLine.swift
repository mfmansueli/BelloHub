//
//  WhatsAppLiveLine.swift
//  BelloHub
//

import SwiftUI

/// The line under her WhatsApp number (MR-B10, MR-O4): the button her clients see, with her first name and the number
/// as they read it, redrawn as she types. The same line in the setup's About you and on Booking page.
struct WhatsAppLiveLine: View {
    /// Her name; the button says its first word.
    let displayName: String
    /// The number as clients read it (`PhoneFormatter.shown`).
    let number: String
    let identifier: String

    @Environment(\.locale) private var locale

    var body: some View {
        let name = displayName.split(separator: " ").first.map(String.init) ?? displayName
        Text(spoken: LocalizedStringResource(
            "bookingSettings.whatsApp.live",
            defaultValue: "Clients see: a “Message \(name) on WhatsApp” button for \(number)."
        ), locale: locale)
        .font(Typography.meta)
        .foregroundStyle(Palette.ink2)
        .accessibilityAddTraits(.updatesFrequently)
        .accessibilityIdentifier(identifier)
    }
}

#if DEBUG
#Preview {
    WhatsAppLiveLine(displayName: "Maria Silva", number: "+55 11 98765-4321", identifier: "preview.whatsAppLive")
        .padding()
        .background(Palette.bg)
}
#endif
