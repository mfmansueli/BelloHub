//
//  FormReviewHeader.swift
//  BelloHub
//

import SwiftUI

/// Who answered, with the photo and the serif name, and under it the form's name as it was sent and when (or that she
/// has seen it). The version shows once there is more than one to tell apart.
struct FormReviewHeader: View {
    let clientID: UUID
    let clientName: String
    let response: FormResponse
    let form: CustomForm
    let formatters: Formatters

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    private static let avatarSize: CGFloat = 56

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Spacing.sm) { parts }
            } else {
                HStack(spacing: Spacing.row) { parts }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("formReview.header")
    }

    @ViewBuilder
    private var parts: some View {
        PhotoAvatar(name: clientName, ownerID: clientID, size: Self.avatarSize)
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: clientName)
                .font(Typography.title)
                .foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Text(spoken: line, locale: locale)
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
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
