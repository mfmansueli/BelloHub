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
                FormNotice(
                    style: .warning, title: "formSend.noPage.title", message: "formSend.noPage.message",
                    actionTitle: "formSend.noPage.open", actionIdentifier: "formSend.fixButton"
                ) { onFix(.bookingPage) }
            case .noHealthForm:
                FormNotice(
                    style: .warning, title: "formSend.noHealth.title", message: "formSend.noHealth.message",
                    actionTitle: "formSend.noHealth.open", actionIdentifier: "formSend.fixButton"
                ) { onFix(.healthForm) }
            case .other(let message):
                StatusLine(text: Text(verbatim: message), icon: .alert, tone: .attention)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formSend.error")
    }
}
