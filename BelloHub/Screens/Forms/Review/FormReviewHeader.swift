//
//  FormReviewHeader.swift
//  BelloHub
//

import SwiftUI

/// Who answered and when, the form's name as it was sent, whether it waits for her, and its version.
struct FormReviewHeader: View {
    let clientName: String
    let response: FormResponse
    let form: CustomForm
    let formatters: Formatters

    var body: some View {
        let when = formatters.recentMoment(response.submittedAt, now: Date(), midSentence: true)
        let version = response.version
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(LocalizedStringResource(
                "formReview.answeredBy", defaultValue: "\(BidiIsolate.wrap(clientName)) · answered \(when)"
            ))
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            WordFitTitle(text: form.title)
            FlowLayout(spacing: Spacing.xs) {
                if response.isNew {
                    StatusChip(label: "clientRecord.timeline.toReview", style: StatusPalette.pending)
                } else {
                    StatusChip(label: "clientRecord.timeline.reviewed", style: StatusPalette.completed)
                }
                StatusChip(
                    text: Text(LocalizedStringResource(
                        "clientRecord.timeline.version", defaultValue: "Version \(version)"
                    )),
                    style: StatusPalette.completed
                )
            }
        }
        .padding(.top, Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("formReview.header")
    }
}
