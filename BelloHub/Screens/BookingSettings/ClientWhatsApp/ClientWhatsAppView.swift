//
//  ClientWhatsAppView.swift
//  BelloHub
//

import SwiftUI

/// "WhatsApp for clients" (D62-1): the number her booking page offers, so every "write to her" button of the page opens
/// a chat with her (a wa.me link: no WhatsApp API). Pushed from the booking page settings.
struct ClientWhatsAppView: View {
    @State private var viewModel: ClientWhatsAppViewModel
    @Environment(\.locale) private var locale

    init(editor: BookingSetupEditor, regionCode: String, signInPhone: String?, toasts: ToastService? = nil) {
        _viewModel = State(initialValue: ClientWhatsAppViewModel(
            editor: editor, regionCode: regionCode, signInPhone: signInPhone, toasts: toasts
        ))
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text("clientWhatsApp.intro").font(Typography.body).foregroundStyle(Palette.ink2)
                if let message = viewModel.saveErrorMessage {
                    ErrorNotice(message: message).accessibilityIdentifier("clientWhatsApp.saveError")
                }
                field
                actions
                if !viewModel.isShown {
                    // Explains the state; the field above is the action (D125: a status line).
                    StatusLine(
                        title: Text("clientWhatsApp.hidden.title"), text: Text("clientWhatsApp.hidden.message"),
                        icon: .info
                    )
                    .accessibilityIdentifier("clientWhatsApp.hiddenNotice")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Palette.bg)
        .navigationTitle(Text("clientWhatsApp.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Sections

    private var field: some View {
        PhoneNumberField(
            title: "clientWhatsApp.field", value: Binding(get: { viewModel.phone }, set: viewModel.edit),
            editor: viewModel.phoneEditor, suggestedCountry: viewModel.suggestedCountry,
            error: PhoneFailureText.resource(
                viewModel.failure, country: viewModel.phone.country, locale: locale
            ),
            identifier: "clientWhatsApp.numberField"
        )
        .environment(\.fieldFocusRequest, viewModel.focusRequest)
    }

    private var actions: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            Button(action: viewModel.save) {
                Text(viewModel.didSave ? "clientWhatsApp.saved" : "clientWhatsApp.save")
            }
            .buttonStyle(.belloPrimary)
            .disabled(viewModel.isSaving)
            .accessibilityIdentifier("clientWhatsApp.saveButton")
            if viewModel.isShown {
                Button(action: viewModel.hide) { Text("clientWhatsApp.hide") }
                    .buttonStyle(.belloTertiary)
                    .disabled(viewModel.isSaving)
                    .accessibilityIdentifier("clientWhatsApp.hideButton")
            }
        }
    }
}

#Preview {
    NavigationStack {
        ClientWhatsAppView(
            editor: BookingSetupEditor(service: BookingSetupService(vault: VaultService(repository: nil))),
            regionCode: "BR", signInPhone: "+5511981234410"
        )
    }
}
