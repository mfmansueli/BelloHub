//
//  AlertsViewModel+Answers.swift
//  BelloHub
//

import Foundation

/// "Answers to review" (P6, D231, F12), and what the sealed mailbox's rows do: kept out of the type's body, which is
/// long enough.
extension AlertsViewModel {
    /// The answers to her forms, the health forms and the consents signed by link she has not opened yet; empty in
    /// tests without them.
    var answersToReview: AnswersToReview {
        AnswersToReview.make(
            responses?.newResponses ?? [], healthForms: mailbox?.imports ?? [],
            consents: responses?.newConsents ?? [], clientNames: clientNames, formTitle: { forms?.form($0)?.title }
        )
    }

    /// She dealt with a check-in or a request, or gave up on an item that does not open: either way it leaves the
    /// list and is acknowledged on the server, so nothing a client sent stays unanswered there.
    ///
    /// The row leaves, so a toast says where it went (I19, I23, I28); no Undo, because the server deletes its copy. A
    /// refusal for good brings the item back with the next sync and says so.
    func resolve(_ item: MailboxAlerts.Item) {
        let lines = AlertsToastLine.resolved(item)
        let refused: @MainActor () -> Void = { [weak self] in self?.toasts?.show(lines.failed.text, kind: .problem) }
        if item.isMessage {
            mailbox?.markHandled(messageID: item.id, onRefused: refused)
        } else {
            mailbox?.dismissUndecryptable(id: item.id, onRefused: refused)
        }
        toasts?.show(lines.done.text)
    }

    /// "Log a reaction" from a check-in: the client's words in the notes, dated when the client sent them (FT-10).
    func incidentPrefill(checkinID: String, locale: Locale) -> IncidentPrefill? {
        guard let message = mailbox?.messages.first(where: { $0.id == checkinID }) else { return nil }
        return CheckinKeeping.prefill(message) { $0.title.resolved(in: locale) }
    }
}
