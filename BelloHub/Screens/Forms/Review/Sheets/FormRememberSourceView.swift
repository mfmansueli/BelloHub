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
                FormReviewHeader(clientName: clientName, response: response, form: form, formatters: formatters)
                FormAnswersCard(rows: content.answers)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.md)
        }
        .background(Palette.bg)
        .navigationTitle(Text("formReview.title"))
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("formRemember.sourceAnswer")
    }
}
