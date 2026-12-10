//
//  FormSendFormsNotice.swift
//  BelloHub
//

import SwiftUI

/// Why the form she came with is not chosen: her forms could not be read, or it is not offered any more.
struct FormSendFormsNotice: View {
    let viewModel: FormSendViewModel

    @Environment(\.locale) private var locale

    @ViewBuilder
    var body: some View {
        if viewModel.formsFailed {
            ErrorNotice(
                message: String(localized: LocalizedStringResource("formSend.error.load").localized(in: locale)),
                actionTitle: "formSend.tryAgain", action: viewModel.load
            )
            .padding(.bottom, Spacing.sm)
            .accessibilityIdentifier("formSend.formsError")
        } else if viewModel.isFormNotOffered {
            InlineNotice(style: .warning, title: "formSend.notOffered.title", message: "formSend.notOffered.message")
                .padding(.bottom, Spacing.sm)
                .accessibilityIdentifier("formSend.notOffered")
        }
    }
}
