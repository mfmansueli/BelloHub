//
//  AnswersToReviewSection.swift
//  BelloHub
//

import SwiftUI

/// "Answers to review" in Alerts (P6, D231, canvas F12): one row per answer to her forms, health form or consent signed
/// by link she has not opened, with the client, the form and when it came, and the shared "To review" chip. A tap opens
/// the review (F16), the health form's answers or the consent's signed copy, which marks it: the row leaves on the way
/// back. The header counts them, quietly.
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
        return NavigationLink(value: route(item)) {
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
        .accessibilityHint(Text(hint(item)))
        .accessibilityIdentifier("alerts.answers.\(item.id)")
        // A tapped notice about a health form still in the mailbox scrolls here (`AlertsFocus.mailboxItem`).
        .background(alignment: .top) {
            if case .healthForm(let itemID, _) = item.opens {
                Color.clear.frame(height: 0).id(AlertsFocus.mailboxItem(id: itemID).anchor).accessibilityHidden(true)
            }
        }
    }

    private func route(_ item: AnswersToReview.Item) -> AgendaRoute {
        switch item.opens {
        case .answer(let responseID): .formResponse(clientID: item.clientID, responseID: responseID)
        case .healthForm(_, let formID): .healthAnswer(clientID: item.clientID, formID: formID)
        case .consent(let consentID, _): .consentCopy(clientID: item.clientID, consentID: consentID)
        }
    }

    private func hint(_ item: AnswersToReview.Item) -> LocalizedStringResource {
        if case .consent = item.opens { return "health.consent.openHint" }
        return LocalizedStringResource("alerts.answers.hint", defaultValue: "Opens the answer")
    }

    /// "Skin check · today, 9:12".
    private func details(_ item: AnswersToReview.Item) -> String {
        let title = item.formTitle.map(BidiIsolate.wrap) ?? fallbackTitle(item)
        return "\(title) · \(formatters.recentMoment(item.receivedAt, now: now))"
    }

    private func fallbackTitle(_ item: AnswersToReview.Item) -> String {
        if case .consent(_, let kind) = item.opens { return kind.title.resolved(in: locale) }
        guard item.isHealthForm else {
            return LocalizedStringResource("alerts.answers.form", defaultValue: "Form").resolved(in: locale)
        }
        return LocalizedStringResource("formSend.choice.health").resolved(in: locale)
    }
}
