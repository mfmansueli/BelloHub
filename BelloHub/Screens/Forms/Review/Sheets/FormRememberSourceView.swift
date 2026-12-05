//
//  FormRememberSourceView.swift
//  BelloHub
//

import SwiftUI

/// "Where it came from" (7A): the answer she is keeping a part of, read only, inside the sheet.
struct FormRememberSourceView: View {
    let content: FormReviewContent
    let response: FormResponse
    let form: CustomForm
    let clientName: String
    let formatters: Formatters

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                FormReviewHeader(
                    clientID: response.clientID, clientName: clientName, response: response, form: form,
                    formatters: formatters
                )
                FormAnswersLine(lines: FormAnswerLine.make(content))
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.md)
        }
        .onClientMist(response.clientID)
        .navigationTitle(Text("formReview.title"))
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("formRemember.sourceAnswer")
    }
}
