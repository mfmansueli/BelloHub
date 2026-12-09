//
//  AnswersToReviewSection.swift
//  BelloHub
//

import SwiftUI

/// "Answers to review" in Alerts (P6, D231, canvas F12): one row per answer to her forms she has not opened, with the
/// client, the form and when it came, and the shared "To review" chip. A tap opens the review (F16), which reviews it:
/// the row leaves on the way back. The header counts them, quietly.
struct AnswersToReviewSection: View {
    let answers: AnswersToReview
    let formatters: Formatters
    let now: Date

    @Environment(\.locale) private var locale

    var body: some View {
        SectionHeader(
            title: Text(LocalizedStringResource("alerts.answers.title", defaultValue: "Answers to review")),
            trailing: .note(Text(verbatim: formatters.number(answers.items.count)), identifier: "alerts.answers.count"),
            identifier: "alerts.answers"
        )
        .motionRow()
        ListCard(dividerInset: PersonRowMetrics.dividerInset) {
            ForEach(answers.items) { row($0) }
        }
        .environment(\.isOnMist, false)
        .motionRow()
    }

    private func row(_ item: AnswersToReview.Item) -> some View {
        let name = item.clientName ?? LocalizedStringResource("calendar.visit.unknownClient").resolved(in: locale)
        return NavigationLink(value: AgendaRoute.formResponse(clientID: item.clientID, responseID: item.id)) {
            PersonRow(name: name, person: .client(item.clientID), accessories: [.chevron]) {
                Text(spoken: details(item), locale: locale)
            } badges: {
                FormLinkStatusChip(status: .toReview)
            }
            .padding(.horizontal, Spacing.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text(LocalizedStringResource("alerts.answers.hint", defaultValue: "Opens the answer")))
        .accessibilityIdentifier("alerts.answers.\(item.id.uuidString)")
    }

    /// "Skin check · today, 9:12".
    private func details(_ item: AnswersToReview.Item) -> String {
        let title = item.formTitle.map(BidiIsolate.wrap)
            ?? LocalizedStringResource("alerts.answers.form", defaultValue: "Form").resolved(in: locale)
        return "\(title) · \(formatters.recentMoment(item.receivedAt, now: now))"
    }
}
