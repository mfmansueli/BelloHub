//
//  FormSendProblemNotice.swift
//  BelloHub
//

import SwiftUI

/// What stopped the link, said where she is, with the way out. The client and the form stay chosen.
struct FormSendProblemNotice: View {
    let problem: FormSendViewModel.Problem
    let onFix: (FormSendFix) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            switch problem {
            case .offline:
                InlineNotice(
                    style: .warning, title: "formSend.offline.title", message: "formSend.offline.message",
                    icon: .wifiSlash
                )
            case .pageNotOnline:
                InlineNotice(style: .warning, title: "formSend.noPage.title", message: "formSend.noPage.message")
                fixButton("formSend.noPage.open", .bookingPage)
            case .noHealthForm:
                InlineNotice(style: .warning, title: "formSend.noHealth.title", message: "formSend.noHealth.message")
                fixButton("formSend.noHealth.open", .healthForm)
            case .other(let message):
                StatusLine(text: Text(verbatim: message), icon: .alert, tone: .attention)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formSend.error")
    }

    private func fixButton(_ title: LocalizedStringKey, _ target: FormSendFix) -> some View {
        Button { onFix(target) } label: { Text(title) }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("formSend.fixButton")
    }
}
