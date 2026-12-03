//
//  ClientFormFields.swift
//  BelloHub
//

import SwiftUI

/// The fields the new-client sheet and the edit screen share: name, WhatsApp number and email, the last two with their
/// confirmation. A problem shows next to its field after the first tap on Save, and the first one takes the focus
/// (`revealsFirstIssue`). When another client already has the number, the form says so and offers to open her.
struct ClientFormFields: View {
    @Bindable var viewModel: ClientFormViewModel
    /// `newClient` or `clientEdit`: the first part of every identifier.
    let idPrefix: String
    let onOpenExisting: (UUID) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            BelloTextField(
                title: "clientForm.name", text: $viewModel.draft.name, prompt: "clientForm.name.prompt",
                errorMessage: viewModel.nameIssue == nil ? nil : "clientForm.name.missing",
                identifier: "\(idPrefix).nameField"
            )
            .textContentType(.name)
            .textInputAutocapitalization(.words)
            .revealed(as: .name, by: viewModel)
            PhoneNumberField(
                title: "clientForm.phone",
                value: Binding(get: { viewModel.draft.phone }, set: viewModel.setPhone),
                editor: viewModel.rules.editor, suggestedCountry: viewModel.rules.suggestedCountry,
                error: phoneError, identifier: "\(idPrefix).phoneField"
            )
            .revealed(as: .phone, by: viewModel)
            PhoneConfirmationField(
                title: "clientForm.confirmPhone", phone: viewModel.draft.phone,
                value: $viewModel.draft.confirmPhone, editor: viewModel.rules.editor,
                prompt: "clientForm.confirmPhone.prompt", error: confirmPhoneError,
                identifier: "\(idPrefix).confirmPhoneField"
            )
            .revealed(as: .confirmPhone, by: viewModel)
            if let existing = viewModel.duplicateNotice {
                duplicateNotice(existing)
            }
            BelloTextField(
                title: "clientForm.email", text: $viewModel.draft.email, prompt: "clientForm.email.prompt",
                errorMessage: emailErrorMessage,
                identifier: "\(idPrefix).emailField"
            )
            .keyboardType(.emailAddress)
            .textContentType(.emailAddress)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .revealed(as: .email, by: viewModel)
            BelloTextField(
                title: "clientForm.confirmEmail", text: $viewModel.draft.confirmEmail,
                prompt: "clientForm.confirmEmail.prompt",
                errorMessage: confirmEmailErrorMessage,
                identifier: "\(idPrefix).confirmEmailField"
            )
            .keyboardType(.emailAddress)
            .textContentType(.emailAddress)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .revealed(as: .confirmEmail, by: viewModel)
        }
    }

    private var phoneError: LocalizedStringResource? {
        if viewModel.phoneMissing { return "clientForm.phone.missing" }
        return PhoneFailureText.resource(
            viewModel.phoneFailure, country: viewModel.draft.phone.country, locale: locale
        )
    }

    private var confirmPhoneError: LocalizedStringResource? {
        viewModel.phoneMismatch ? "clientForm.phone.mismatch" : nil
    }

    private var emailErrorMessage: LocalizedStringKey? {
        if viewModel.emailIssue != nil { return "clientForm.email.invalid" }
        return nil
    }

    private var confirmEmailErrorMessage: LocalizedStringKey? {
        if viewModel.emailMismatch { return "clientForm.email.mismatch" }
        return nil
    }

    private func duplicateNotice(_ existingID: UUID) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            InlineNotice(style: .warning, title: "clientForm.duplicate.title", message: "clientForm.duplicate.message")
            Button { onOpenExisting(existingID) } label: { Text("clientForm.duplicate.open") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("\(idPrefix).openExistingButton")
        }
        .accessibilityIdentifier("\(idPrefix).duplicateNotice")
    }
}
