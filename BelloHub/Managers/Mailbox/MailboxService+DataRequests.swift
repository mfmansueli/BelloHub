//
//  MailboxService+DataRequests.swift
//  BelloHub
//

import Foundation

/// JOURNEY-01: a client's copy or deletion request, from the card to "handled": the steps she took (export, deletion,
/// the chat to tell the client), when it came, and the log of answered requests on Privacy. Dates and ids only.
extension MailboxService {
    /// She took a step on the request's card.
    func noteDataRequest(_ step: DataRequestProgress.Step, itemID: String) {
        var progress = dataRequests[itemID] ?? DataRequestProgress()
        progress.note(step, at: currentDate())
        dataRequests[itemID] = progress
        persist()
    }

    /// When the client sent it (her page's time when known, else when the server got it): the deadline counts from it.
    func receivedAt(itemID: String) -> Date? {
        messages.first { $0.id == itemID }.map { $0.submittedAt ?? $0.receivedAt }
    }

    /// Called as she marks a message handled: a data request goes into the answered log, its steps are let go.
    func noteAnswered(messageID: String) {
        guard let message = messages.first(where: { $0.id == messageID }),
              case .dataRequest(let request, _, _, _) = message.content else { return }
        answeredRequests.append(AnsweredDataRequest(
            id: messageID, isDeletion: request == "delete", receivedAt: message.submittedAt ?? message.receivedAt,
            answeredAt: currentDate()
        ))
        dataRequests[messageID] = nil
        persist()
    }
}
