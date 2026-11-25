//
//  ClientWhatsAppView.swift
//  BelloHub
//

import SwiftUI

/// "WhatsApp for clients" (D62-1): the number her booking page offers, so every "write to her" button of the page opens
/// a chat with her (a wa.me link: no WhatsApp API). Pushed from the booking page settings.
struct ClientWhatsAppView: View {
    @State private var viewModel: ClientWhatsAppViewModel

    init(editor: BookingSetupEditor, regionCode: String, signInPhone: String?) {
        _viewModel = State(initialValue: ClientWhatsAppViewModel(
            editor: editor, regionCode: regionCode, signInPhone: signInPhone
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
                    InlineNotice(
                        style: .info, title: "clientWhatsApp.hidden.title", message: "clientWhatsApp.hidden.message"
                    )
                    .accessibilityIdentifier("clientWhatsApp.hiddenNotice")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background(Palette.bg)
        .navigationTitle(Text("clientWhatsApp.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Sections

    private var field: some View {
        BelloTextField(
            title: "clientWhatsApp.field", text: Binding(
                get: { viewModel.number }, set: { viewModel.number = $0; viewModel.edited() }
            ),
            prompt: "clientForm.phone.prompt", errorMessage: failureMessage, identifier: "clientWhatsApp.numberField"
        )
        .keyboardType(.phonePad)
        .textContentType(.telephoneNumber)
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

    /// The same sentences the client form and sign-in use for a number that cannot be right.
    private var failureMessage: LocalizedStringKey? {
        switch viewModel.failure {
        case .none: nil
        case .empty, .tooShort: "onb.signIn.error.phoneShort"
        case .tooLong, .implausibleLength: "onb.signIn.error.phone"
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
