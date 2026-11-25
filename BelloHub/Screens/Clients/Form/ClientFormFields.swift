//
//  ClientFormFields.swift
//  BelloHub
//

import SwiftUI

/// The three fields the new-client sheet and the edit screen share: name, WhatsApp number and email, each typed once.
/// A problem shows next to its field after the first tap on Save, and the number's problem is the normalizer's own (too
/// short, not a number of this country). Under the number, the form shows it as it will be saved, so a wrong country
/// or a missing digit is seen without a second "confirm" field. When another client already has the number, the form
/// says so and offers to open her.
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
            BelloTextField(
                title: "clientForm.phone", text: $viewModel.draft.phone, prompt: "clientForm.phone.prompt",
                errorMessage: phoneErrorMessage, identifier: "\(idPrefix).phoneField"
            )
            .keyboardType(.phonePad)
            .textContentType(.telephoneNumber)
            if phoneErrorMessage == nil, let saved = viewModel.phoneAsSaved {
                phoneAsSaved(saved)
            }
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
        }
    }

    private var phoneErrorMessage: LocalizedStringKey? {
        if viewModel.phoneMissing { return "clientForm.phone.missing" }
        if let failure = viewModel.phoneFailure { return Self.message(for: failure) }
        return nil
    }

    private var emailErrorMessage: LocalizedStringKey? {
        if viewModel.emailMissing { return "clientForm.email.missing" }
        if viewModel.emailIssue != nil { return "clientForm.email.invalid" }
        return nil
    }

    /// The number in the form it is saved and used; isolated left to right so an Arabic sentence keeps "+55" first.
    private func phoneAsSaved(_ number: String) -> some View {
        let shown = BidiIsolate.wrapLeftToRight(number)
        return Text(LocalizedStringResource(
            "clientForm.phone.savedAs", defaultValue: "Will be saved as \(shown)"
        ).localized(in: locale))
            .font(Typography.footnote)
            .foregroundStyle(Palette.ink2)
            .padding(.top, -Spacing.sm)
            .accessibilityIdentifier("\(idPrefix).phoneAsSaved")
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

    /// The same two sentences the sign-in screen uses for a phone number that cannot be right.
    private static func message(for failure: PhoneNormalizer.Failure) -> LocalizedStringKey {
        switch failure {
        case .empty, .tooShort: "onb.signIn.error.phoneShort"
        case .tooLong, .implausibleLength: "onb.signIn.error.phone"
        }
    }
}
