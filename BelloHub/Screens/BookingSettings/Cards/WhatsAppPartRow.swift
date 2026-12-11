//
//  WhatsAppPartRow.swift
//  BelloHub
//

import SwiftUI

/// WhatsApp on her page, edited where it is shown (MR-B10, BB4, D288; the WhatsApp-for-clients screen went, item 14):
/// the number field, the line with the button clients see, and Save once she changed it. Hide takes the button off her
/// page. The number starts as her sign-in phone (D62-1).
struct WhatsAppPartRow: View {
    @State private var viewModel: ClientWhatsAppViewModel
    let booking: BookingSettingsViewModel
    let signInPhone: String?
    /// Bumped by the thumbnail's WhatsApp part: the field takes the focus.
    let focusSignal: Int

    @Environment(\.locale) private var locale

    init(viewModel: BookingSettingsViewModel, signInPhone: String?, focusSignal: Int = 0) {
        booking = viewModel
        self.signInPhone = signInPhone
        self.focusSignal = focusSignal
        _viewModel = State(initialValue: ClientWhatsAppViewModel(
            editor: viewModel.editor, regionCode: viewModel.regionCode, signInPhone: signInPhone,
            toasts: viewModel.toasts
        ))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            PhoneNumberField(
                title: "clientWhatsApp.title", value: Binding(get: { viewModel.phone }, set: viewModel.edit),
                editor: viewModel.phoneEditor,
                error: PhoneFailureText.resource(viewModel.failure, country: viewModel.phone.country, locale: locale),
                identifier: "clientWhatsApp.numberField"
            )
            .environment(\.fieldFocusRequest, viewModel.focusRequest)
            if let message = viewModel.saveErrorMessage {
                FailureNotice(message: message, retry: viewModel.save)
                    .accessibilityIdentifier("clientWhatsApp.saveError")
            }
            if let number = shownNumber {
                let name = booking.professionalName
                Text(spoken: LocalizedStringResource(
                    "bookingSettings.whatsApp.live",
                    defaultValue: "Clients see: a “Message \(name) on WhatsApp” button for \(number)."
                ), locale: locale)
                .font(Typography.meta).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.updatesFrequently)
                .accessibilityIdentifier("bookingSettings.whatsAppLive")
            } else {
                Text("clientWhatsApp.hidden.message").font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("clientWhatsApp.hiddenNotice")
            }
            HStack(spacing: Spacing.md) {
                Button(action: viewModel.save) { Text(viewModel.didSave ? "clientWhatsApp.saved" : "common.save") }
                    .buttonStyle(.belloLink)
                    .disabled(viewModel.isSaving)
                    .accessibilityIdentifier("clientWhatsApp.saveButton")
                if viewModel.isShown {
                    Button(action: viewModel.hide) { Text("clientWhatsApp.hide") }
                        .buttonStyle(.belloLink)
                        .disabled(viewModel.isSaving)
                        .accessibilityIdentifier("clientWhatsApp.hideButton")
                }
            }
        }
        .padding(Spacing.md)
        .id(PageThumbnail.Part.whatsApp)
        .onChange(of: focusSignal) { viewModel.requestFocus() }
    }

    /// The number her page offers now (saved), shown as clients read it; nil while the page shows no button.
    private var shownNumber: String? {
        ClientWhatsApp.published(stored: booking.setup.clientWhatsAppE164, signInPhone: signInPhone)
            .map(PhoneFormatter.shown)
    }
}
