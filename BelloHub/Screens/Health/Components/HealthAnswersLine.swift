//
//  HealthAnswersLine.swift
//  BelloHub
//

import SwiftUI

/// The line (D163) of the answers of one health form, answered in the app before D60 or sent from the booking page,
/// and who gave them and when. Read-only. For a form filled in for someone under 18 it ends with the young person's
/// name (D17); the page above it says the form is for a minor (`HealthMinorLine`, D173).
struct HealthAnswersLine: View {
    let viewModel: ClientHealthViewModel
    let form: HealthForm
    /// The answers shown before "See all" (F16); nil shows every one.
    var limit: Int?
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            let all = viewModel.answerRows
            let rows = limit.map { Array(all.prefix($0)) } ?? all
            ForEach(rows) { row in
                HealthAnswerRow(
                    name: row.name, value: row.value, isAnswered: row.isAnswered,
                    isLast: !form.isForMinor && row.id == rows.last?.id,
                    identifier: "healthAnswer.answer.\(row.key)"
                )
            }
            // Folded or not, the young person's name stays with the answers.
            if form.isForMinor {
                let name = form.minorName ?? ""
                HealthAnswerRow(
                    name: text("health.minor.name"), value: name, isAnswered: !name.isEmpty, isLast: true,
                    identifier: "healthAnswer.minorName"
                )
            }
            footer
        }
    }

    // MARK: - Footer

    private var footer: some View {
        Text(spoken: reportedByLine, locale: locale)
            .font(Typography.footnote)
            .foregroundStyle(Palette.ink2)
            .padding(.top, Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityIdentifier("healthAnswer.reportedBy")
    }

    /// "Reported by Ana · Sep 12", or "Filled in by you · Sep 12" when the professional filled it in herself.
    private var reportedByLine: String {
        let name = BidiIsolate.wrap(viewModel.clientFirstName)
        let date = form.signedAt.map { viewModel.formatters.shortDate($0) }
        let resource: LocalizedStringResource
        switch (form.filledBy, date) {
        case (.client, let date?):
            resource = LocalizedStringResource(
                "health.reportedBy.client", defaultValue: "Reported by \(name) · \(date)"
            )
        case (.client, nil):
            resource = LocalizedStringResource("health.reportedBy.clientUndated", defaultValue: "Reported by \(name)")
        case (.professional, let date?):
            resource = LocalizedStringResource(
                "health.reportedBy.professional", defaultValue: "Filled in by you · \(date)"
            )
        case (.professional, nil):
            resource = LocalizedStringResource(
                "health.reportedBy.professionalUndated", defaultValue: "Filled in by you"
            )
        }
        return String(localized: resource.localized(in: locale))
    }

    private func text(_ key: LocalizedStringResource) -> String {
        String(localized: key.localized(in: locale))
    }
}
