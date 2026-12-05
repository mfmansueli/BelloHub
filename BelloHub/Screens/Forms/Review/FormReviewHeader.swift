//
//  FormReviewHeader.swift
//  BelloHub
//

import SwiftUI

/// Who answered, with the photo and the serif name, and under it the form's name as it was sent and when (or that she
/// has seen it). The version shows once there is more than one to tell apart. The layout is `ClientAnswerHeader`,
/// shared with the health form answer page.
struct FormReviewHeader: View {
    let clientID: UUID
    let clientName: String
    let response: FormResponse
    let form: CustomForm
    let formatters: Formatters

    @Environment(\.locale) private var locale

    var body: some View {
        ClientAnswerHeader(clientID: clientID, clientName: clientName, line: line, identifier: "formReview.header")
    }

    /// "Skin follow-up · today, 15:51", "Skin follow-up · reviewed today · Version 2".
    private var line: String {
        let now = Date()
        let title = BidiIsolate.wrap(form.title)
        let first: String
        if let reviewedAt = response.reviewedAt, !response.isNew {
            let day = formatters.recentDay(reviewedAt, now: now, midSentence: true)
            first = LocalizedStringResource(
                "formReview.header.reviewed", defaultValue: "\(title) · reviewed \(day)"
            ).resolved(in: locale)
        } else {
            first = "\(title) · \(formatters.recentMoment(response.submittedAt, now: now, midSentence: true))"
        }
        guard response.version > 1 else { return first }
        let version = response.version
        return [
            first,
            LocalizedStringResource("clientRecord.timeline.version", defaultValue: "Version \(version)")
                .resolved(in: locale)
        ].joined(separator: " · ")
    }
}
